// FORK: cs21 -- CustomCodeDoc/change-sets/cs21-game-log.md

#include "PreviousLog.h"

#include "FileSystem.h"

#include <filesystem>
#include <system_error>

bool Log::KeepPreviousLog(const std::string &filename, const std::string &previous)
{
	const auto path = [](const std::string &name) {
		return std::filesystem::u8path(FileSystem::JoinPathBelow(FileSystem::userFiles.GetRoot(), name));
	};

	std::error_code error;
	std::filesystem::rename(path(filename), path(previous), error);
	return !error;
}
