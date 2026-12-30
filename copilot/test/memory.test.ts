// FORK: cs19 -- CustomCodeDoc/change-sets/cs19-log-book.md
// The memory of an earlier first officer has to reach the AI with any answer, also with a refusal.
import assert from "node:assert/strict";
import { test } from "node:test";
import { news, type Reply } from "../src/game.ts";

test("the memory goes along with the news, and only when the game sends one", () => {
  const reply: Reply = { game: "g1", busy: false, player_messages: [], events: [], memory: { doing: "Trip to Earth" } };
  assert.deepEqual(news(reply), { memory: { doing: "Trip to Earth" } });
  assert.deepEqual(news({ ...reply, memory: undefined }), {});
});
