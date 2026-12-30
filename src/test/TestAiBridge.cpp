// Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
// Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

// FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
// The AI copilot's web server, without a game: this test takes the game's place.

#ifndef _WIN32

#include "aibridge/AiBridge.h"
#include "Json.h"
#include "doctest/doctest.h"

#include <arpa/inet.h>
#include <atomic>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <netinet/in.h>
#include <string>
#include <sys/socket.h>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>

namespace {
	std::string Send(const std::string &data)
	{
		const int fd = socket(AF_INET, SOCK_STREAM, 0);
		sockaddr_in address = {};
		address.sin_family = AF_INET;
		address.sin_port = htons(uint16_t(AiBridge::Port()));
		address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
		if (connect(fd, reinterpret_cast<sockaddr *>(&address), sizeof(address)) != 0) {
			close(fd);
			return "no connection";
		}
		send(fd, data.data(), data.size(), 0);
		std::string answer;
		char buffer[4096];
		ssize_t n;
		while ((n = recv(fd, buffer, sizeof(buffer), 0)) > 0)
			answer.append(buffer, size_t(n));
		close(fd);
		return answer;
	}

	std::string Post(const std::string &body, const std::string &token, const std::string &more = "")
	{
		return Send("POST /rpc HTTP/1.1\r\nHost: 127.0.0.1:" + std::to_string(AiBridge::Port()) + "\r\nX-Pioneer-Token: " + token + "\r\n" + more + "Content-Length: " + std::to_string(body.size()) + "\r\n\r\n" + body);
	}

	bool Has(const std::string &text, const std::string &part) { return text.find(part) != std::string::npos; }
} // namespace

TEST_CASE("AI bridge")
{
	char folder[] = "/tmp/pioneer-ai-bridge-XXXXXX";
	REQUIRE(mkdtemp(folder));
	REQUIRE(AiBridge::Start(folder));
	const std::string file = std::string(folder) + "/bridge.json";
	Json info;
	std::ifstream(file) >> info;
	const std::string token = info["token"];
	const std::string order = R"({"method":"status","params":{}})";

	SUBCASE("only the user can read the token")
	{
		struct stat s;
		REQUIRE(stat(file.c_str(), &s) == 0);
		CHECK((s.st_mode & 0777) == 0600);
		CHECK(token.size() == 48);
		CHECK(info["port"] == AiBridge::Port());
	}

	SUBCASE("strangers and browsers are refused")
	{
		CHECK(Has(Post(order, "wrong"), " 401 "));
		CHECK(Has(Post(order, token, "Origin: http://example.com\r\n"), " 403 "));
		CHECK(Has(Send("GET /health HTTP/1.1\r\nHost: example.com\r\n\r\n"), " 403 "));
		CHECK(Has(Post("{", token), " 400 "));
		CHECK(Has(Post("[]", token), " 400 "));
		CHECK(Has(Post(order, token, "Transfer-Encoding: chunked\r\n"), " 400 "));
		CHECK(Has(Post(std::string(300 * 1024, ' '), token), " 413 "));
		CHECK(Has(Post(std::string(1000, '['), token), " 400 "));
		AiBridge::Call call;
		CHECK_FALSE(AiBridge::Next(call)); // none of them got as far as the game
	}

	SUBCASE("a request reaches the game, and its answer comes back")
	{
		std::string answer;
		std::thread client([&] { answer = Post(order, token); });
		AiBridge::Call call;
		while (!AiBridge::Next(call))
			std::this_thread::sleep_for(std::chrono::milliseconds(5));
		CHECK(call.body == order);
		CHECK(AiBridge::IsWaiting(call.id));
		CHECK(AiBridge::Reply(call.id, R"({"ok":true,"result":42})"));
		client.join();
		CHECK(Has(answer, " 200 "));
		CHECK(Has(answer, R"("result":42)"));
		CHECK_FALSE(AiBridge::Reply(call.id, "{}"));
	}

	SUBCASE("the AI that writes missions has a token of its own")
	{
		const std::string storyFile = std::string(folder) + "/missions.json";
		struct stat s;
		REQUIRE(stat(storyFile.c_str(), &s) == 0);
		CHECK((s.st_mode & 0777) == 0600);
		Json story;
		std::ifstream(storyFile) >> story;
		CHECK(story["token"] != token);
		for (const bool isStory : { true, false }) {
			std::thread client([&] { Post(order, isStory ? story["token"].get<std::string>() : token); });
			AiBridge::Call call;
			while (!AiBridge::Next(call))
				std::this_thread::sleep_for(std::chrono::milliseconds(5));
			CHECK(call.story == isStory);
			AiBridge::Reply(call.id, "{}");
			client.join();
		}
	}

	SUBCASE("each copy of the game has a file of its own")
	{
		const std::string own = std::string(folder) + "/bridge-" + std::to_string(AiBridge::Port()) + ".json";
		Json info;
		std::ifstream(own) >> info;
		CHECK(info["token"] == token);
		AiBridge::Stop();
		CHECK(access(own.c_str(), F_OK) != 0);

		// The first name belongs to another copy that is open: the parent process stands in for it. It keeps its file.
		std::ofstream(file) << Json({ { "port", 1 }, { "token", "other" }, { "pid", int(getppid()) } });
		REQUIRE(AiBridge::Start(folder));
		std::ifstream(file) >> info;
		CHECK(info["token"] == "other");
		AiBridge::Stop();
		CHECK(access(file.c_str(), F_OK) == 0);

		// Left behind by a copy that has crashed: the next one takes the name
		std::ofstream(file) << Json({ { "port", 1 }, { "token", "crashed" }, { "pid", 99999999 } });
		REQUIRE(AiBridge::Start(folder));
		std::ifstream(file) >> info;
		CHECK(info["token"] != "crashed");
	}

	SUBCASE("without a flight the AI is told so")
	{
		CHECK(Has(Post(order, token), "no flight is open"));
	}

	SUBCASE("closing the game does not wait for an open call")
	{
		std::string answer;
		std::thread client([&] { answer = Post(R"({"method":"wait","timeout":60})", token); });
		AiBridge::Call call;
		while (!AiBridge::Next(call))
			std::this_thread::sleep_for(std::chrono::milliseconds(5));
		AiBridge::Stop();
		client.join();
		CHECK(Has(answer, "closing"));
	}

	AiBridge::Stop();
	CHECK(access(file.c_str(), F_OK) != 0);
	CHECK(access((std::string(folder) + "/missions.json").c_str(), F_OK) != 0);
	rmdir(folder);
}

#endif

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-26 - cs03: First version: the copilot's web server, tested without a game.
// 2026-12-26 - cs07: The two tokens are told apart.
// 2026-12-28 - B-096: Each copy of the game has a file of its own.
//------------------------------------------------------------------------------------/
