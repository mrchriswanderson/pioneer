// The link to the game, tested against a stand-in for the game's web server.
import assert from "node:assert/strict";
import { copyFile, mkdir, mkdtemp, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test, type TestContext } from "node:test";
import { Game, GameError, news } from "../src/game.ts";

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

test("a radio message is told as one line of text, and confirmed like the player's words", async (t) => {
  const fake = await fakeGame(t, () => ({ radio_messages: [{ id: 9, time: 1, important: false, text: "10:00 Port: Welcome" }] }));
  const game = new Game(fake.file);
  const reply = await game.call("status");
  assert.deepEqual(news(reply), { radio_messages: ["10:00 Port: Welcome"] });
  game.delivered(reply);
  await game.call("status");
  assert.equal(fake.requests[1].seen, 9);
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

// Several copies of the game in one folder. Each answers 'hello' with its own ship, or says that it has no flight.
async function severalGames(t: TestContext, ships: (string | null)[]) {
  const folder = await mkdtemp(join(tmpdir(), "copilot-"));
  const games = [];
  for (const ship of ships) {
    const methods: string[] = [];
    const server = createServer(async (req, res) => {
      let body = "";
      for await (const part of req) body += part;
      methods.push(JSON.parse(body).method);
      res.end(JSON.stringify(ship ? { ok: true, game: ship, result: { ship }, player_messages: [], events: [] } : { ok: false, error: "Pioneer is running, but no flight is open." }));
    });
    await new Promise<void>((done) => server.listen(0, "127.0.0.1", done));
    const { port } = server.address() as AddressInfo;
    const close = () => { server.close(); server.closeAllConnections(); };
    t.after(close);
    const info = JSON.stringify({ port, token: `token-${port}`, api: 1, started: 1798500000 });
    await writeFile(join(folder, `bridge-${port}.json`), info);
    if (!games.length) await writeFile(join(folder, "bridge.json"), info);
    games.push({ port, methods, close, file: join(folder, `bridge-${port}.json`) });
  }
  return { first: join(folder, "bridge.json"), games };
}

test("with several copies the AI must choose, and then stays with its copy", async (t) => {
  const { first, games: [a, b] } = await severalGames(t, ["ANNA", "BERT"]);
  const game = new Game(first);
  await assert.rejects(game.call("fly"), (e) => e instanceof GameError && /2 copies/.test(e.message) && e.message.includes("ANNA") && e.message.includes("BERT") && /pioneer_game/.test(e.message));
  assert.ok(![...a!.methods, ...b!.methods].includes("fly"));
  await game.use(b!.port);
  assert.deepEqual((await game.call("status")).result, { ship: "BERT" });
  assert.deepEqual((await game.copies()).filter((c) => c.connected).map((c) => c.number), [b!.port]);
  await assert.rejects(game.use(1), /No open copy/);
  await game.use(a!.port);
  assert.ok(b!.methods.includes("bye"));
  assert.deepEqual((await game.call("status")).result, { ship: "ANNA" });
});

test("another copy that opens or closes does not take the AI away", async (t) => {
  const { first, games: [a, b] } = await severalGames(t, ["ANNA", null]);
  const game = new Game(first);
  const reply = await game.call("status"); // only one has a flight
  assert.deepEqual(reply.result, { ship: "ANNA" });
  assert.match(reply.events[0]!.text, new RegExp(`number ${a!.port}`));
  b!.close();
  assert.deepEqual((await game.call("status")).events, []);
  assert.deepEqual((await game.copies()).map((c) => c.number), [a!.port]); // the file of a crashed copy is no copy
});

test("a picture is read from the game's own folder, and nothing else is", async (t) => {
  const fake = await fakeGame(t, () => ({}));
  const user = await mkdtemp(join(tmpdir(), "copilot-"));
  await mkdir(join(user, "ai-bridge"));
  await mkdir(join(user, "screenshots"));
  await copyFile(fake.file, join(user, "ai-bridge", "bridge.json"));
  await writeFile(join(user, "screenshots", "ai-20261231-090000.jpg"), "picture");
  await writeFile(join(user, "screenshots", "screenshot-20261231-090000.png"), "the player's own");
  const game = new Game(join(user, "ai-bridge", "bridge.json"));
  assert.equal(Buffer.from(await game.picture("ai-20261231-090000.jpg"), "base64").toString(), "picture");
  for (const file of ["../ai-bridge/bridge.json", "screenshot-20261231-090000.png", "/etc/hosts", "", undefined]) {
    await assert.rejects(game.picture(file), /no picture in it/);
  }
  await assert.rejects(game.picture("ai-20261231-090001.jpg"), /could not be read/);
});
