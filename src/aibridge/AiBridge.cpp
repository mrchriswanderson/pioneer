// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md

#include "aibridge/AiBridge.h"

#include "Json.h"
#include "buildopts.h"
#include "core/Log.h"

#ifdef _WIN32

// Not written for Windows yet. The game runs as always, without the bridge.
namespace AiBridge {
	bool Start(const std::string &, int)
	{
		Log::Info("AI bridge: not available on Windows yet\n");
		return false;
	}
	void Stop() {}
	int Port() { return 0; }
	bool Next(Call &) { return false; }
	bool Reply(unsigned, const std::string &) { return false; }
	bool IsWaiting(unsigned) { return false; }
} // namespace AiBridge

#else

#include <algorithm>
#include <arpa/inet.h>
#include <cctype>
#include <cerrno>
#include <chrono>
#include <condition_variable>
#include <csignal>
#include <cstring>
#include <ctime>
#include <deque>
#include <fcntl.h>
#include <fstream>
#include <list>
#include <map>
#include <memory>
#include <mutex>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <poll.h>
#include <random>
#include <sstream>
#include <stdexcept>
#include <sys/socket.h>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>

namespace {
	using Clock = std::chrono::steady_clock;
	using std::chrono::milliseconds;
	using std::chrono::seconds;

	constexpr size_t MAX_HEAD = 16 * 1024;
	constexpr size_t MAX_BODY = 256 * 1024;
	constexpr size_t MAX_CONNECTIONS = 16;
	constexpr int MAX_DEPTH = 16; // of the JSON
	constexpr auto READ_LIMIT = seconds(10); // for a whole request
	constexpr auto NOBODY_HOME = seconds(3); // the game has not looked for requests for this long

	struct Pending {
		std::string body;
		bool story = false; // from the AI that writes missions
		std::string reply;
		bool taken = false; // the game has it
		bool done = false;
	};

	struct Connection {
		int fd = -1;
		bool finished = false;
		std::thread thread;
	};

	std::mutex s_lock; // guards everything below
	std::condition_variable s_answered;
	bool s_running = false;
	std::map<unsigned, std::shared_ptr<Pending>> s_calls;
	std::deque<unsigned> s_inbox;
	unsigned s_nextId = 1;
	Clock::time_point s_lastLook;
	std::list<Connection> s_connections;

	std::thread s_acceptThread;
	int s_listener = -1;
	int s_port = 0;
	std::string s_token;
	std::string s_infoFile; // of this copy of the game only: bridge-PORT.json
	std::string s_firstFile; // bridge.json, for a copilot that knows only this name. It belongs to the first copy that is open
	std::string s_storyToken; // FORK: cs07 -- for the AI that writes missions
	std::string s_storyFile;
	std::string s_firstStoryFile;

	std::string ErrorBody(const std::string &message)
	{
		return Json({ { "ok", false }, { "error", message } }).dump(-1, ' ', false, Json::error_handler_t::replace);
	}

	std::string NewToken()
	{
		std::random_device random; // the system's own source on macOS and Linux
		std::string token;
		for (int i = 0; i < 6; i++) {
			char part[9];
			snprintf(part, sizeof(part), "%08x", unsigned(random()));
			token += part;
		}
		return token;
	}

	bool TokenMatches(const std::string &given, const std::string &token)
	{
		if (given.size() != token.size()) return false;
		unsigned char diff = 0; // always look at every character, so that the time taken tells nothing
		for (size_t i = 0; i < given.size(); i++)
			diff |= static_cast<unsigned char>(given[i] ^ token[i]);
		return diff == 0;
	}

	bool SendAll(int fd, const std::string &data)
	{
		size_t sent = 0;
		while (sent < data.size()) {
#ifdef MSG_NOSIGNAL
			const ssize_t n = send(fd, data.data() + sent, data.size() - sent, MSG_NOSIGNAL);
#else
			const ssize_t n = send(fd, data.data() + sent, data.size() - sent, 0);
#endif
			if (n < 0 && errno == EINTR) continue;
			if (n <= 0) return false;
			sent += size_t(n);
		}
		return true;
	}

	void Respond(int fd, int status, const std::string &body)
	{
		const char *reason = status == 200 ? "OK" : status == 400 ? "Bad Request" : status == 401 ? "Unauthorized" : status == 403 ? "Forbidden" : status == 413 ? "Content Too Large" : status == 503 ? "Service Unavailable" : "Not Found";
		std::ostringstream out;
		out << "HTTP/1.1 " << status << ' ' << reason << "\r\n"
			<< "Content-Type: application/json; charset=utf-8\r\n"
			<< "Content-Length: " << body.size() << "\r\n"
			<< "Cache-Control: no-store\r\nConnection: close\r\n\r\n"
			<< body;
		SendAll(fd, out.str());
	}

	// Waits for more bytes until the deadline. False when the other side is gone or too slow.
	bool ReadMore(int fd, std::string &data, Clock::time_point deadline)
	{
		for (;;) {
			const auto left = std::chrono::duration_cast<milliseconds>(deadline - Clock::now()).count();
			if (left <= 0) return false;
			pollfd p = { fd, POLLIN, 0 };
			const int ready = poll(&p, 1, int(left));
			if (ready < 0 && errno == EINTR) continue;
			if (ready <= 0) return false;
			char buffer[8192];
			const ssize_t n = recv(fd, buffer, sizeof(buffer), 0);
			if (n < 0 && errno == EINTR) continue;
			if (n <= 0) return false;
			data.append(buffer, size_t(n));
			return true;
		}
	}

	std::string Trim(const std::string &s)
	{
		const size_t from = s.find_first_not_of(" \t");
		if (from == std::string::npos) return "";
		return s.substr(from, s.find_last_not_of(" \t") - from + 1);
	}

	std::string Lower(std::string s)
	{
		for (char &c : s)
			c = char(tolower(static_cast<unsigned char>(c)));
		return s;
	}

	struct Request {
		std::string verb, path, body;
		std::map<std::string, std::string> headers;
	};

	// Reads one request. Returns 0, or the HTTP status that says what is wrong with it, or -1 to just hang up.
	int ReadRequest(int fd, Request &request)
	{
		const auto deadline = Clock::now() + READ_LIMIT;
		std::string data;
		size_t end;
		while ((end = data.find("\r\n\r\n")) == std::string::npos) {
			if (data.size() > MAX_HEAD) return 413;
			if (!ReadMore(fd, data, deadline)) return -1;
		}
		if (end > MAX_HEAD) return 413;

		std::istringstream head(data.substr(0, end));
		std::string line;
		std::getline(head, line);
		std::istringstream first(line);
		if (!(first >> request.verb >> request.path)) return 400;
		while (std::getline(head, line)) {
			if (!line.empty() && line.back() == '\r') line.pop_back();
			const size_t colon = line.find(':');
			if (colon == std::string::npos || colon == 0) return 400;
			// a header that comes twice could be read differently by two readers
			if (!request.headers.emplace(Lower(line.substr(0, colon)), Trim(line.substr(colon + 1))).second) return 400;
		}

		if (request.headers.count("transfer-encoding")) return 400;
		size_t length = 0;
		const auto given = request.headers.find("content-length");
		if (given != request.headers.end()) {
			const std::string &digits = given->second;
			if (digits.empty() || digits.find_first_not_of("0123456789") != std::string::npos) return 400;
			if (digits.size() > 9) return 413;
			length = std::stoul(digits);
		}
		if (length > MAX_BODY) return 413;
		request.body = data.substr(end + 4);
		while (request.body.size() < length)
			if (!ReadMore(fd, request.body, deadline)) return -1;
		request.body.resize(length);
		return 0;
	}

	bool IsLocalHost(const std::string &host)
	{
		const std::string port = ":" + std::to_string(s_port);
		return host == "127.0.0.1" + port || host == "localhost" + port;
	}

	bool HungUp(int fd)
	{
		pollfd p = { fd, POLLIN, 0 };
		if (poll(&p, 1, 0) <= 0) return false;
		char c;
		const ssize_t n = recv(fd, &c, 1, MSG_PEEK | MSG_DONTWAIT);
		return n == 0 || (n < 0 && errno != EAGAIN && errno != EWOULDBLOCK && errno != EINTR);
	}

	void Forget(unsigned id)
	{
		s_calls.erase(id);
		for (auto i = s_inbox.begin(); i != s_inbox.end(); ++i)
			if (*i == id) {
				s_inbox.erase(i);
				break;
			}
	}

	// Hands the request to the game and waits for its answer. An empty text means that the caller has gone.
	std::string Submit(int fd, const std::string &body, bool story, double timeout)
	{
		const auto call = std::make_shared<Pending>();
		call->body = body;
		call->story = story;
		const auto start = Clock::now();
		const auto deadline = start + milliseconds(int64_t(timeout * 1000));

		std::unique_lock<std::mutex> lock(s_lock);
		const unsigned id = s_nextId++;
		s_calls[id] = call;
		s_inbox.push_back(id);
		for (;;) {
			s_answered.wait_for(lock, milliseconds(250), [&] { return call->done || !s_running; });
			if (call->done) return call->reply;
			const char *problem = nullptr;
			const auto now = Clock::now();
			if (!s_running)
				problem = "Pioneer is closing.";
			else if (!call->taken && now - start > NOBODY_HOME && now - s_lastLook > NOBODY_HOME)
				problem = "Pioneer is running, but no flight is open, or it is still loading. Ask the player to start or load a game. Nothing was done.";
			else if (now > deadline)
				problem = call->taken ? "The game took too long to answer. The order may still be carried out: check the status before you repeat it." : "The game is too busy to answer. Nothing was done.";
			if (problem) {
				Forget(id);
				return ErrorBody(problem);
			}
			if (HungUp(fd)) {
				Forget(id);
				return "";
			}
		}
	}

	void Handle(int fd)
	{
		Request request;
		const int problem = ReadRequest(fd, request);
		if (problem < 0) return;
		if (problem > 0) return Respond(fd, problem, ErrorBody(problem == 413 ? "The request is too large" : "This is not a request that the bridge understands"));

		// A web page in the player's browser must never drive the game. A browser sends Origin with such a request, and a
		// page that hides behind a name of its own for 127.0.0.1 shows that name in Host.
		if (request.headers.count("origin") || request.headers.count("sec-fetch-site")) return Respond(fd, 403, ErrorBody("Requests from a browser are refused"));
		if (!IsLocalHost(Lower(request.headers["host"]))) return Respond(fd, 403, ErrorBody("The Host header is not this computer"));

		if (request.verb == "GET" && request.path == "/health")
			return Respond(fd, 200, Json({ { "ok", true }, { "name", "pioneer-ai-bridge" }, { "api", AiBridge::API_VERSION }, { "version", PIONEER_VERSION } }).dump());
		if (request.verb != "POST" || request.path != "/rpc") return Respond(fd, 404, ErrorBody("There is only POST /rpc"));
		const std::string &token = request.headers["x-pioneer-token"];
		const bool story = TokenMatches(token, s_storyToken);
		if (!story && !TokenMatches(token, s_token)) return Respond(fd, 401, ErrorBody("The X-Pioneer-Token header is missing or wrong"));

		double timeout = 30;
		try {
			const Json json = Json::parse(request.body, [](int depth, Json::parse_event_t, Json &) {
				if (depth > MAX_DEPTH) throw std::runtime_error("too deep");
				return true;
			});
			if (!json.is_object() || !json.contains("method") || !json["method"].is_string()) return Respond(fd, 400, ErrorBody("The request needs a \"method\""));
			if (json.contains("params") && !json["params"].is_object()) return Respond(fd, 400, ErrorBody("\"params\" must be an object"));
			if (json.contains("timeout")) {
				if (!json["timeout"].is_number()) return Respond(fd, 400, ErrorBody("\"timeout\" must be a number of seconds"));
				timeout = std::min(900.0, std::max(1.0, json["timeout"].get<double>()));
			}
		} catch (const std::exception &) {
			return Respond(fd, 400, ErrorBody("The request is not valid JSON"));
		}

		const std::string reply = Submit(fd, request.body, story, timeout);
		if (!reply.empty()) Respond(fd, 200, reply);
	}

	void Serve(Connection *connection)
	{
		try {
			Handle(connection->fd);
		} catch (const std::exception &) {
			// nothing that one request does may stop the game
		}
		std::lock_guard<std::mutex> lock(s_lock);
		shutdown(connection->fd, SHUT_RDWR);
		close(connection->fd);
		connection->fd = -1;
		connection->finished = true;
	}

	// Clears away the connections that are over. The lock is held; a finished thread has let go of it for the last time.
	void Sweep()
	{
		for (auto i = s_connections.begin(); i != s_connections.end();) {
			if (i->finished) {
				i->thread.join();
				i = s_connections.erase(i);
			} else
				++i;
		}
	}

	void AcceptLoop(int listener)
	{
		for (;;) {
			pollfd p = { listener, POLLIN, 0 };
			const int ready = poll(&p, 1, 200);
			std::lock_guard<std::mutex> lock(s_lock);
			if (!s_running) return;
			Sweep();
			if (ready <= 0) continue;
			const int fd = accept(listener, nullptr, nullptr);
			if (fd < 0) continue;
			fcntl(fd, F_SETFL, fcntl(fd, F_GETFL) & ~O_NONBLOCK);
			fcntl(fd, F_SETFD, FD_CLOEXEC);
			const int on = 1;
			setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, &on, sizeof(on));
#ifdef SO_NOSIGPIPE
			setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof(on));
#endif
			const timeval limit = { 10, 0 };
			setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &limit, sizeof(limit));
			if (s_connections.size() >= MAX_CONNECTIONS) {
				close(fd);
				continue;
			}
			s_connections.emplace_back();
			Connection *connection = &s_connections.back();
			connection->fd = fd;
			connection->thread = std::thread(Serve, connection);
		}
	}

	int Listen(int port)
	{
		const int fd = socket(AF_INET, SOCK_STREAM, 0);
		if (fd < 0) return -1;
		const int on = 1;
		setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &on, sizeof(on));
		fcntl(fd, F_SETFD, FD_CLOEXEC);
		fcntl(fd, F_SETFL, O_NONBLOCK);
		sockaddr_in address = {};
		address.sin_family = AF_INET;
		address.sin_port = htons(uint16_t(port));
		address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
		if (bind(fd, reinterpret_cast<sockaddr *>(&address), sizeof(address)) == 0 && listen(fd, 16) == 0) return fd;
		close(fd);
		return -1;
	}

	// Writes the port and a token where only the user can read them. The file appears in one step.
	bool WriteInfo(const std::string &file, const std::string &token)
	{
		const std::string temp = file + "." + std::to_string(getpid()) + ".tmp";
		unlink(temp.c_str());
		const int fd = open(temp.c_str(), O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0600);
		if (fd < 0) return false;
		const std::string text = Json({ { "port", s_port }, { "token", token }, { "api", AiBridge::API_VERSION }, { "version", PIONEER_VERSION }, { "pid", int(getpid()) }, { "started", int64_t(time(nullptr)) } }).dump() + "\n";
		const bool written = write(fd, text.data(), text.size()) == ssize_t(text.size());
		close(fd);
		return written && rename(temp.c_str(), file.c_str()) == 0;
	}

	// Does the file belong to another copy of the game that is still open? A crash leaves a file behind.
	bool IsTaken(const std::string &path)
	{
		std::ifstream file(path);
		const Json info = Json::parse(file, nullptr, false);
		if (!info.is_object() || !info.contains("pid") || !info["pid"].is_number_integer()) return false;
		const pid_t pid = info["pid"].get<pid_t>();
		return pid > 1 && pid != getpid() && (kill(pid, 0) == 0 || errno == EPERM);
	}

	// Another copy of the game may have written its own file since, and that one stays.
	void RemoveInfo(const std::string &path, const std::string &token)
	{
		std::ifstream file(path);
		std::stringstream text;
		text << file.rdbuf();
		if (text.str().find(token) != std::string::npos) unlink(path.c_str());
	}
} // namespace

namespace AiBridge {

	bool Start(const std::string &folder, int firstPort)
	{
		if (s_port) return true;
		for (int port = firstPort; port < firstPort + 10 && s_listener < 0; port++) {
			s_listener = Listen(port);
			if (s_listener >= 0) s_port = port;
		}
		if (s_listener < 0) {
			Log::Warning("AI bridge: no free port from {} to {}\n", firstPort, firstPort + 9);
			return false;
		}
		s_token = NewToken();
		s_storyToken = NewToken();
		mkdir(folder.c_str(), 0700);
		chmod(folder.c_str(), 0700);
		// Only one copy of the game can have this port, so no other copy writes these two files
		s_infoFile = folder + "/bridge-" + std::to_string(s_port) + ".json";
		s_storyFile = folder + "/missions-" + std::to_string(s_port) + ".json";
		s_firstFile = folder + "/bridge.json";
		s_firstStoryFile = folder + "/missions.json";
		if (!WriteInfo(s_infoFile, s_token) || !WriteInfo(s_storyFile, s_storyToken)) {
			RemoveInfo(s_infoFile, s_token);
			Log::Warning("AI bridge: cannot write to {}\n", folder);
			close(s_listener);
			s_listener = -1;
			s_port = 0;
			return false;
		}
		if (!IsTaken(s_firstFile)) WriteInfo(s_firstFile, s_token);
		if (!IsTaken(s_firstStoryFile)) WriteInfo(s_firstStoryFile, s_storyToken);
		s_running = true;
		s_lastLook = Clock::time_point();
		s_acceptThread = std::thread(AcceptLoop, s_listener);
		Log::Info("AI bridge: listening on 127.0.0.1:{}\n", s_port); // never the token
		return true;
	}

	void Stop()
	{
		if (!s_port) return;
		RemoveInfo(s_infoFile, s_token);
		RemoveInfo(s_storyFile, s_storyToken);
		RemoveInfo(s_firstFile, s_token);
		RemoveInfo(s_firstStoryFile, s_storyToken);
		{
			std::lock_guard<std::mutex> lock(s_lock);
			s_running = false;
		}
		s_answered.notify_all();
		s_acceptThread.join();
		close(s_listener);
		{
			std::lock_guard<std::mutex> lock(s_lock);
			for (Connection &connection : s_connections)
				if (connection.fd >= 0) shutdown(connection.fd, SHUT_RD); // ends a read; an answer can still go out
		}
		for (Connection &connection : s_connections)
			connection.thread.join();
		s_connections.clear();
		s_calls.clear();
		s_inbox.clear();
		s_listener = -1;
		s_port = 0;
	}

	int Port() { return s_port; }

	bool Next(Call &out)
	{
		std::lock_guard<std::mutex> lock(s_lock);
		s_lastLook = Clock::now();
		if (s_inbox.empty()) return false;
		out.id = s_inbox.front();
		s_inbox.pop_front();
		const auto call = s_calls.at(out.id);
		call->taken = true;
		out.body = call->body;
		out.story = call->story;
		return true;
	}

	bool Reply(unsigned id, const std::string &json)
	{
		const bool valid = Json::accept(json);
		std::lock_guard<std::mutex> lock(s_lock);
		const auto found = s_calls.find(id);
		if (found == s_calls.end()) return false;
		found->second->reply = valid ? json : ErrorBody("The game's answer could not be sent. The order may have been carried out: check the status.");
		found->second->done = true;
		s_calls.erase(found);
		s_answered.notify_all();
		return true;
	}

	bool IsWaiting(unsigned id)
	{
		std::lock_guard<std::mutex> lock(s_lock);
		return s_calls.count(id) != 0;
	}

} // namespace AiBridge

#endif // _WIN32

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-26 - cs03: First version: an AI copilot can fly the player's ship.
// 2026-12-26 - cs07: A second token, for the AI that writes missions.
// 2026-12-28 - B-096: Each copy of the game has a file of its own.
//------------------------------------------------------------------------------------/
