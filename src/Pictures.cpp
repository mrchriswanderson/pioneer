//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: src/Pictures.cpp
// Version: 1.0.0
// Changed: 2026-12-31 08:50:00 AM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
//   See Pictures.h. The graphics card is read on the main thread. The file is written on a thread of its own, because packing
//   a large picture takes longer than a frame.
//------------------------------------------------------------------------------------/

#include "Pictures.h"

#include "FileSystem.h"
#include "core/Log.h"
#include "graphics/Graphics.h"
#include "graphics/Renderer.h"

#include <SDL_image.h>
#include <algorithm>
#include <atomic>
#include <cstring>
#include <ctime>
#include <thread>

namespace {
	struct Order {
		bool wanted = false; // asked for, and not taken yet
		bool ready = false;  // finished, and nobody has fetched it
		int maxWidth = 0;
		Pictures::Result result;
	};

	Order s_player, s_ai;
	Order *s_writing = nullptr; // the one that the thread works on
	std::thread s_thread;
	std::atomic<bool> s_written{ false };

	std::string NewName(const char *before, const char *after)
	{
		char when[32];
		const time_t now = time(nullptr);
		strftime(when, sizeof(when), "%Y%m%d-%H%M%S", localtime(&now));
		return std::string(before) + when + after;
	}

	void Write(Graphics::ScreendumpState picture, int maxWidth, bool png, std::string path, Pictures::Result *result)
	{
		int width = 0, height = 0;
		std::vector<Uint8> pixels = Pictures::Shrink(picture, maxWidth, width, height);
		SDL_Surface *surface = SDL_CreateRGBSurfaceWithFormatFrom(pixels.data(), width, height, 24, width * 3, SDL_PIXELFORMAT_RGB24);
		const bool saved = surface && (png ? IMG_SavePNG(surface, path.c_str()) : IMG_SaveJPG(surface, path.c_str(), 90)) == 0;
		SDL_FreeSurface(surface);
		result->width = width;
		result->height = height;
		if (!saved) result->file.clear();
		s_written = true;
	}

	// The names hold the time, so the oldest comes first
	void DeleteOld()
	{
		std::vector<FileSystem::FileInfo> files;
		FileSystem::userFiles.ReadDirectory(Pictures::FOLDER, files);
		std::vector<std::string> names;
		for (const auto &info : files) {
			const std::string name = info.GetName();
			if (info.IsFile() && name.size() == 22 && name.compare(0, 3, "ai-") == 0 && name.compare(18, 4, ".jpg") == 0) names.push_back(name);
		}
		std::sort(names.begin(), names.end());
		for (size_t i = 0; i + Pictures::KEEP_FOR_AI < names.size(); i++)
			FileSystem::userFiles.RemoveFile(FileSystem::JoinPathBelow(Pictures::FOLDER, names[i]));
	}

	void Finish()
	{
		s_thread.join();
		if (s_writing->result.file.empty())
			Log::Warning("A picture of the game could not be saved.\n");
		else
			Log::Info("Picture {} saved, {} x {}\n", s_writing->result.file, s_writing->result.width, s_writing->result.height);
		s_writing->ready = true;
		if (s_writing == &s_ai) DeleteOld();
		s_writing = nullptr;
	}

	void Take(Graphics::Renderer *renderer, Order &order)
	{
		order.wanted = false;
		order.result = {};
		Graphics::ScreendumpState picture;
		if (!renderer->ReadFrame(picture) || !FileSystem::userFiles.MakeDirectory(Pictures::FOLDER)) {
			Log::Warning("A picture of the game could not be taken.\n");
			order.ready = true;
			return;
		}
		const bool png = &order == &s_player;
		order.result.file = png ? NewName("screenshot-", ".png") : NewName("ai-", ".jpg");
		const std::string path = FileSystem::JoinPathBelow(FileSystem::userFiles.GetRoot(), FileSystem::JoinPathBelow(Pictures::FOLDER, order.result.file));
		s_writing = &order;
		s_written = false;
		s_thread = std::thread(Write, std::move(picture), order.maxWidth, png, path, &order.result);
	}

	bool Ask(Order &order, int maxWidth)
	{
		if (order.wanted || s_writing == &order) return false;
		order.wanted = true;
		order.ready = false;
		order.maxWidth = maxWidth;
		return true;
	}

	bool Next(Order &order, Pictures::Result &out)
	{
		if (!order.ready) return false;
		order.ready = false;
		out = order.result;
		return true;
	}
} // namespace

namespace Pictures {

	bool TakeForPlayer() { return Ask(s_player, 0); }
	bool TakeForAI(int maxWidth) { return Ask(s_ai, maxWidth); }
	bool NextForPlayer(Result &out) { return Next(s_player, out); }
	bool NextForAI(Result &out) { return Next(s_ai, out); }

	void Frame(Graphics::Renderer *renderer)
	{
		if (s_writing && s_written) Finish();
		if (s_writing) return;
		if (s_player.wanted)
			Take(renderer, s_player);
		else if (s_ai.wanted)
			Take(renderer, s_ai);
	}

	void Stop()
	{
		if (s_writing) Finish();
		s_player = {};
		s_ai = {};
	}

	std::vector<Uint8> Shrink(const Graphics::ScreendumpState &from, int maxWidth, int &width, int &height)
	{
		const int w = int(from.width), h = int(from.height);
		width = maxWidth > 0 ? std::min(w, maxWidth) : w;
		height = width == w ? h : std::max(1, int((int64_t(h) * width + w / 2) / w));
		std::vector<Uint8> out(size_t(width) * height * 3);
		// the first row of the graphics card is the lowest one
		const auto row = [&](int y) { return from.pixels.get() + size_t(h - 1 - y) * from.stride; };
		if (width == w) {
			for (int y = 0; y < h; y++)
				for (int x = 0; x < w; x++)
					memcpy(&out[(size_t(y) * w + x) * 3], row(y) + size_t(x) * from.bpp, 3);
			return out;
		}
		// Each new pixel is the average of what it covers, with parts of pixels at the edges. So thin letters stay readable
		const double stepX = double(w) / width, stepY = double(h) / height;
		for (int y = 0; y < height; y++) {
			const double top = y * stepY, bottom = std::min((y + 1) * stepY, double(h));
			for (int x = 0; x < width; x++) {
				const double left = x * stepX, right = std::min((x + 1) * stepX, double(w));
				double sum[3] = { 0, 0, 0 }, area = 0;
				for (int v = int(top); v < h && v < bottom; v++) {
					const double high = std::min(bottom, v + 1.0) - std::max(top, double(v));
					for (int u = int(left); u < w && u < right; u++) {
						const double part = high * (std::min(right, u + 1.0) - std::max(left, double(u)));
						const Uint8 *pixel = row(v) + size_t(u) * from.bpp;
						for (int c = 0; c < 3; c++)
							sum[c] += part * pixel[c];
						area += part;
					}
				}
				for (int c = 0; c < 3; c++)
					out[(size_t(y) * width + x) * 3 + c] = Uint8(sum[c] / area + 0.5);
			}
		}
		return out;
	}

} // namespace Pictures

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-31 - 1.0.0: First version, for cs81 (Chris: the AI takes pictures, to find faults more easily).
//------------------------------------------------------------------------------------/
