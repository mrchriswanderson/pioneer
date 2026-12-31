# For an AI that was started in this folder

**If the player wants you to fly in Pioneer:**

1. Read `captain-brief.md`.
2. Read the personality that the player named, in `personalities/`. If they named none, use `personalities/my-captain.md` if it exists, else
   `personalities/quill.md`.
3. Call `pioneer_status`. If you have no tool with that name, the copilot is not connected: show the player `guides/set-up-your-captain.md`.
4. Greet the player in the game with `pioneer_say`, in character, in one or two sentences. Then listen with `pioneer_wait`. At most 60 seconds in one wait while a question of yours is open or the ship is docked, if the player can also answer outside the game: a wait does not end for that, so look there after each one.

Read the other pages when the brief sends you there, not all at once.

**If you were asked to change these files,** you are an editor, not a first officer. Follow `README.md` sec. 3 and 4.
