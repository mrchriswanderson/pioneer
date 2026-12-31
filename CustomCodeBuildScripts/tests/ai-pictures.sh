#!/usr/bin/env bash
#=====================================================================================\
# Project: Pioneer
#    Repo: pioneer
#    File: CustomCodeBuildScripts/tests/ai-pictures.sh
# Version: 1.0.0
# Changed: 2026-12-31 09:10:00 AM PST
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# Notes:
#   FORK: cs81 -- CustomCodeDoc/change-sets/cs81-ai-pictures.md
#   Asks for pictures as the AI copilot does, over the game's local web server, in a hidden window: in flight and on the
#   system map. The game must refuse one too soon after another, on the map with ships, while the settings are open, and
#   when the player has switched it off. Then it presses F12. It also checks that old pictures are deleted.
#   The pictures and the game's log of the last run are in build/test-logs/ai-pictures/, to look at.
#   Started by CustomCodeBuildScripts/test-mac.sh.
#
#   Limit: 150 seconds
#-------------------------------------------------------------------------------------/

set -euo pipefail

# The game deletes no file when the path of its folder has a link in it, and /var is one on a Mac
HOME=$(cd "$HOME" && pwd -P)
export HOME
USER_FOLDER="$HOME/Library/Application Support/Pioneer"
PICTURES="$USER_FOLDER/screenshots"
LOG="$HOME/ai-pictures.txt"
mkdir -p "$USER_FOLDER/data/modules" "$PICTURES"

# An error of the game opens a box and waits for a click. In this test the box is a line in the log, and the game ends.
# A file with the name press-f12 presses that key once.
cat > "$HOME/boxes.c" <<'C'
#include <SDL.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
static int to_log(uint32_t flags, const char *title, const char *message, SDL_Window *window)
{
	printf("BOX %s: %s\n", title, message);
	fflush(stdout);
	_exit(9);
}
__attribute__((used, section("__DATA,__interpose"))) static struct { const void *new_one, *old_one; } boxes = { (const void *)to_log, (const void *)SDL_ShowSimpleMessageBox };
static void *keys(void *nothing)
{
	char file[1024];
	snprintf(file, sizeof(file), "%s/press-f12", getenv("HOME"));
	while (access(file, F_OK)) usleep(100000);
	SDL_Event event;
	SDL_zero(event);
	event.type = SDL_KEYDOWN;
	event.key.state = SDL_PRESSED;
	event.key.keysym.sym = SDLK_F12;
	event.key.keysym.scancode = SDL_SCANCODE_F12;
	SDL_PushEvent(&event);
	return 0;
}
__attribute__((constructor)) static void start(void) { pthread_t thread; pthread_create(&thread, 0, keys, 0); }
C
# shellcheck disable=SC2046 # the flags are several words
cc -dynamiclib -undefined dynamic_lookup $(pkg-config --cflags sdl2) -o "$HOME/boxes.dylib" "$HOME/boxes.c"

# The test moves the screen with notes for the Log Book, because the AI has no command for it
cat > "$USER_FOLDER/data/modules/PictureTest.lua" <<'LUA'
local Engine, Event, Game = require 'Engine', require 'Event', require 'Game'
local LogBook, ui = require 'modules.LogBook.LogBook', require 'pigui'
local steps = {
	map = function() Game.SetView('SystemView') end,
	ships_on = function() Game.systemView:SetVisibility('SHIPS_ON') end,
	ships_off = function() Game.systemView:SetVisibility('SHIPS_OFF') end,
	flight = function() Game.SetView('WorldView') end,
	settings = function() ui.optionsWindow:open() end,
	close = function() ui.optionsWindow:close() end,
	forbid = function() Engine.SettingsSetInt('AiMayTakePictures', 0) end,
}
local write = LogBook.write
LogBook.write = function(text)
	if not steps[text] then return write(text) end
	steps[text]()
	return { step = text }
end
Event.Register('onGameStart', function() print('PICTURETEST ready') end)
LUA

# 45 pictures of before. The game keeps the newest 40
for i in $(seq 10 54); do echo old > "$PICTURES/ai-20200101-0000$i.jpg"; done
echo mine > "$PICTURES/screenshot-20200101-000000.png"

cd "$ROOT"
DYLD_INSERT_LIBRARIES="$HOME/boxes.dylib" "${PIONEER:-$ROOT/build/pioneer}" -sa=0,0,0,0,18 HiddenWindow=1 DisableSound=1 HeadtrackingPort=0 EnableJoystick=0 VSync=0 ScrWidth=1920 ScrHeight=1080 > "$LOG" 2>&1 &
game=$!

# Function fail - Show the end of the game's log and the reason, and stop the game
fail() {
  tail -n 30 "$LOG"
  echo "[ai-pictures] Error: $*" >&2
  kill -KILL "$game" 2>/dev/null || true
  exit 1
}

# Function ask - Send one request as the AI. Arguments: the method, and its arguments in JSON
ask() {
  local info="$USER_FOLDER/ai-bridge/bridge.json" port token
  port=$(sed -n 's/.*"port": *\([0-9]*\).*/\1/p' "$info"); token=$(sed -n 's/.*"token": *"\([^"]*\)".*/\1/p' "$info")
  ANSWER=$(curl -s -m 20 -H 'Content-Type: application/json' -H "X-Pioneer-Token: $token" -H 'User-Agent:' \
    -d "{\"client\":\"test\",\"method\":\"$1\",\"params\":$2${GAME_ID:+,\"game\":\"$GAME_ID\"}}" "http://127.0.0.1:$port/rpc") || fail "$1: no answer"
  ANSWER=$(sed 's/"events":\[[^]]*\]//' <<< "$ANSWER")
  GAME_ID=$(sed -n 's/.*"game":"\([^"]*\)".*/\1/p' <<< "$ANSWER")
  echo "$1 $2: ${ANSWER:0:400}"
}

# Function step - Change something in the game, and let it draw a few frames
step() { ask log "{\"note\":\"$1\"}"; grep -q "\"step\":\"$1\"" <<< "$ANSWER" || fail "the step $1 was not done"; sleep 1.5; }

# Function refused - Ask for a picture, and expect this reason
refused() { ask screenshot '{}'; grep -q '"ok":false' <<< "$ANSWER" && grep -Eq "$1" <<< "$ANSWER" || fail "not refused with: $1"; }

# Function picture - Ask for a picture. Arguments: the arguments in JSON, the screen, and the size that is expected
picture() {
  local file
  ask screenshot "$1"
  file=$(grep -oE 'ai-[0-9]{8}-[0-9]{6}[.]jpg' <<< "$ANSWER" | head -n 1) || fail "no picture"
  grep -q "\"screen\":\"$2\"" <<< "$ANSWER" || fail "not the screen '$2'"
  [ -s "$PICTURES/$file" ] || fail "$file is missing"
  [ "$(sips -g pixelWidth -g pixelHeight "$PICTURES/$file" | awk '/pixel/ { printf "%s ", $2 }')" = "$3 " ] || fail "$file has another size than $3"
  # a screen of one color packs to a few KB
  [ "$(stat -f %z "$PICTURES/$file")" -gt 30000 ] || fail "$file is empty"
}

GAME_ID=
until grep -q 'PICTURETEST ready' "$LOG"; do kill -0 "$game" 2>/dev/null || fail "the game stopped by itself"; sleep 0.2; done
sleep 2
picture '{}' flight '1456 819'
refused 'one picture in 10 seconds'
[ "$(find "$PICTURES" -name 'ai-*.jpg' | wc -l)" -eq 40 ] || fail "there are not 40 pictures for the AI"
[ ! -e "$PICTURES/ai-20200101-000010.jpg" ] || fail "the oldest picture is still there"
[ -e "$PICTURES/screenshot-20200101-000000.png" ] || fail "a picture of the player is gone"
sleep 10
step map
step ships_on
refused 'shows every ship'
step ships_off
picture '{"size":"full"}' 'system map' '1920 1080'
step flight
sleep 10
step settings
refused 'settings or the saved games are open'
step close
step forbid
refused 'AI Copilot control'

touch "$HOME/press-f12"
for _ in $(seq 50); do ls "$PICTURES"/screenshot-202[^0]*.png > /dev/null 2>&1 && grep -q 'Picture screenshot-' "$LOG" && break; sleep 0.2; done
grep 'Picture screenshot-.*1920 x 1080' "$LOG" || fail "F12 made no picture"
sleep 1

kill -TERM "$game"
status=0
wait "$game" || status=$?
[ "$status" -eq 0 ] || fail "the game ended with exit status $status"
rm -rf "$ROOT/build/test-logs/ai-pictures"
mkdir -p "$ROOT/build/test-logs/ai-pictures"
cp "$LOG" "$ROOT/build/test-logs/ai-pictures/game.txt"
find "$PICTURES" -type f -size +1k -exec cp {} "$ROOT/build/test-logs/ai-pictures/" \;
if grep -E '^(Error|Fatal|BOX)|[.]lua:[0-9]+: |Lua UI code|imgui-error' "$LOG"; then fail "the game reported an error"; fi
# Pioneer itself has one OpenGL error in TextureGL at the start of every game on a Mac
if grep -A 3 "OpenGL error" "$LOG" | grep "In function" | grep -v TextureGL; then fail "an OpenGL error"; fi
echo "The AI gets a picture of the flight and of the map without ships, and none when it may not. F12 works too."

#=====================================================================================\
# Change Log (oldest first; add new entries at the end)
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
# 2026-12-31 - 1.0.0: First version, for cs81.
#-------------------------------------------------------------------------------------/
