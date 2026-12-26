// The link to the game, tested against a stand-in for the game's web server.
import assert from "node:assert/strict";
import { mkdtemp, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test, type TestContext } from "node:test";
import { Game, GameError } from "../src/game.ts";

async function fakeGame(t: TestContext, answer: (request: any) => object, api = 1) {
  const requests: any[] = [];
  const headers: any[] = [];
  const server = createServer(async (req, res) => {
    let body = "";
    for await (const part of req) body += part;
    requests.push(JSON.parse(body));
    headers.push(req.headers);
    res.end(JSON.stringify({ ok: true, game: "g1", player_messages: [], events: [], ...answer(requests.at(-1)) }));
  });
  await new Promise<void>((done) => server.listen(0, "127.0.0.1", done));
  t.after(() => server.close());
  const file = join(await mkdtemp(join(tmpdir(), "copilot-")), "bridge.json");
  await writeFile(file, JSON.stringify({ port: (server.address() as AddressInfo).port, token: "secret", api }));
  return { file, requests, headers };
}

test("a call has the token, and nothing that a browser sends", async (t) => {
  const fake = await fakeGame(t, () => ({ result: { ok: 1 } }));
  assert.deepEqual((await new Game(fake.file).call("status")).result, { ok: 1 });
  assert.equal(fake.headers[0]["x-pioneer-token"], "secret");
  assert.ok(!Object.keys(fake.headers[0]).some((h) => h === "origin" || h.startsWith("sec-")));
});

test("a player's line is confirmed only after the AI has it", async (t) => {
  const fake = await fakeGame(t, () => ({ player_messages: [{ id: 7, text: "hi" }] }));
  const game = new Game(fake.file);
  await game.call("status");
  const second = await game.call("status");
  game.delivered(second);
  await game.call("status");
  assert.deepEqual(fake.requests.map((r) => r.seen), [0, 0, 7]);
  assert.deepEqual(fake.requests.map((r) => r.game), [undefined, "g1", "g1"]);
});

test("a refusal carries the reason and the player's words", async (t) => {
  const fake = await fakeGame(t, () => ({ ok: false, error: "Nothing was done.", player_messages: [{ id: 1, text: "stop" }] }));
  await assert.rejects(new Game(fake.file).call("fly"), (e) => e instanceof GameError && /Nothing was done[^]*stop/.test(e.message));
});

test("no game, a closed game and an unfit game are said plainly", async (t) => {
  await assert.rejects(new Game("/nowhere/bridge.json").call("status"), /not running/);
  const closed = join(await mkdtemp(join(tmpdir(), "copilot-")), "bridge.json");
  await writeFile(closed, JSON.stringify({ port: 1, token: "x", api: 1 }));
  await assert.rejects(new Game(closed).call("status"), /not running/);
  const unfit = await fakeGame(t, () => ({}), 2);
  await assert.rejects(new Game(unfit.file).call("status"), /do not fit/);
});
