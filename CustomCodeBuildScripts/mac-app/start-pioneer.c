//====================================================================================\
// Project: Pioneer
//    Repo: pioneer
//    File: CustomCodeBuildScripts/mac-app/start-pioneer.c
// Version: 1.0.0
// Changed: 2026-12-25 06:50:59 PM PST
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// Notes:
//   The small program that macOS starts when Pioneer.app is opened. The game looks for
//   data/ in the current folder, and a double-click starts in /. So this goes to
//   Contents/Resources first and then becomes the game, Contents/MacOS/pioneer.
//
//   It is C and not a shell script, because macOS cannot put a lasting signature on a
//   script, and an app with a broken signature is reported as damaged after a download.
//
//   package-mac-app.sh compiles it.
//------------------------------------------------------------------------------------/

#include <libgen.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

// Function main - Go to the app's data and start the game there
int main(int argc, char **argv)
{
	char given[PATH_MAX], own[PATH_MAX], game[PATH_MAX], resources[PATH_MAX];
	uint32_t size = sizeof(given);
	(void)argc;
	if (_NSGetExecutablePath(given, &size) != 0 || !realpath(given, own)) {
		fprintf(stderr, "[start-pioneer] Error: cannot find where the app is.\n");
		return 1;
	}
	const char *folder = dirname(own);
	if (snprintf(game, sizeof(game), "%s/pioneer", folder) >= (int)sizeof(game) ||
		snprintf(resources, sizeof(resources), "%s/../Resources", folder) >= (int)sizeof(resources)) {
		fprintf(stderr, "[start-pioneer] Error: the path to the app is too long. Move it to another folder.\n");
		return 1;
	}
	if (chdir(resources) != 0) {
		perror("[start-pioneer] Error: cannot open the app's Resources folder");
		return 1;
	}
	argv[0] = game;
	execv(game, argv);
	perror("[start-pioneer] Error: cannot start the game");
	return 1;
}

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-25 - 1.0.0: First version (Chris: a release of the Mac version).
//------------------------------------------------------------------------------------/
