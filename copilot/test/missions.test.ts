// FORK: cs07 -- CustomCodeDoc/change-sets/cs07-story-missions.md
// The mission server against a stand-in for the game: which token it uses, and which commands it sends.
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createInterface } from "node:readline";
import { test } from "node:test";

test("the storyteller uses its own token and only its own commands", async () => {
  const seen: { token: unknown; method: string; params: Record<string, unknown> }[] = [];
  const game = createServer(async (request, response) => {
    let body = "";
    for await (const part of request) body += part;
    const { method, params } = JSON.parse(body);
    seen.push({ token: request.headers["x-pioneer-token"], method, params });
    response.end(JSON.stringify({ ok: true, game: "g1", result: { did: method }, player_messages: [], events: [] }));
  });
  await new Promise<void>((done) => game.listen(0, "127.0.0.1", done));
  const home = mkdtempSync(join(tmpdir(), "pioneer-missions-"));
  const folder = join(home, "ai-bridge");
  mkdirSync(folder, { recursive: true });
  const { port } = game.address() as { port: number };
  writeFileSync(join(folder, "bridge.json"), JSON.stringify({ port, api: 1, token: "copilot" }));
  writeFileSync(join(folder, "missions.json"), JSON.stringify({ port, api: 1, token: "stories" }));

  const child = spawn(process.execPath, [join(import.meta.dirname, "..", "src", "missions.ts")], { env: { ...process.env, PIONEER_USER_DIR: home }, stdio: ["pipe", "pipe", "inherit"] });
  const lines = createInterface({ input: child.stdout })[Symbol.asyncIterator]();
  let id = 0;
  const rpc = async (method: string, params: unknown) => {
    child.stdin.write(JSON.stringify({ jsonrpc: "2.0", id: ++id, method, params }) + "\n");
    for (;;) {
      const message = JSON.parse((await lines.next()).value);
      if (message.id === id) return message.result ?? message.error;
    }
  };
  try {
    await rpc("initialize", { protocolVersion: "2025-06-18", capabilities: {}, clientInfo: { name: "test", version: "1" } });
    child.stdin.write(JSON.stringify({ jsonrpc: "2.0", method: "notifications/initialized" }) + "\n");
    const { tools } = await rpc("tools/list", {});
    assert.deepEqual(tools.map((t: { name: string }) => t.name).sort(), ["story_check", "story_context", "story_game", "story_list", "story_offer", "story_wait", "story_withdraw"]);

    // A field that the game does not know must reach the game, which refuses it by name
    const mission = { title: "A", client: { name: "B" }, advert: "c", request: "{stop1}", stops: [{ place: "body:1", message: "d" }], reward: 9 };
    for (const call of [{ name: "story_context", arguments: {} }, { name: "story_offer", arguments: { system: "Sol", mission } }]) {
      const result = await rpc("tools/call", call);
      assert.ok(!result.isError, JSON.stringify(result));
    }
    assert.deepEqual(seen.map((s) => s.method), ["context", "offer"]);
    assert.ok(seen.every((s) => s.token === "stories"));
    assert.deepEqual(seen[1]!.params, { system: "Sol", mission });
  } finally {
    child.stdin.end();
    await new Promise((done) => child.on("exit", done));
    game.close();
    rmSync(home, { recursive: true, force: true });
  }
});

//====================================================================================\
// Change Log (oldest first; add new entries at the end)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
// 2026-12-26 - cs07: First version: the mission server, against a stand-in for the game.
// 2026-12-28 - B-096: Works with several copies of the game at the same time.
//------------------------------------------------------------------------------------/
