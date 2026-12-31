// The link to the game: JSON over HTTP to the small web server inside the game. It listens on this computer only and wants
// the token that the game writes anew at every start.
import { randomUUID } from "node:crypto";
import { existsSync } from "node:fs";
import { readdir, readFile } from "node:fs/promises";
import { request } from "node:http";
import { homedir, platform } from "node:os";
import { basename, dirname, join } from "node:path";

const API = 1;

export type Line = { id: number; text: string };
export type Reply = {
  game: string; busy: boolean; result?: Record<string, unknown>;
  player_messages: Line[]; events: Line[]; radio_messages?: Line[]; memory?: Record<string, unknown>;
};

type Info = { port: number; token: string; api: number; version?: string; started?: number };

/** One open copy of the game, as the player and the AI can tell it from the others. */
export type Copy = { number: number; started?: string; connected?: true; flight: Record<string, unknown> | string };

/** The game's user folder, as the game itself finds it. */
export function userDir(): string {
  if (process.env.PIONEER_USER_DIR) return process.env.PIONEER_USER_DIR;
  const home = homedir();
  if (platform() === "darwin") return join(home, "Library", "Application Support", "Pioneer");
  if (platform() === "win32") return join(home, "Documents", "Pioneer");
  if (existsSync(join(home, ".pioneer"))) return join(home, ".pioneer");
  return join(process.env.XDG_DATA_HOME || join(home, ".local", "share"), "pioneer");
}

/** A refusal in plain words. The AI reads it, so it says what to do next. */
export class GameError extends Error {}

const NOT_RUNNING = "Pioneer is not running, or this copy of it has no AI bridge. Ask the player to start the game and to start or load a flight. Nothing was done.";

const RESTARTED = "The game was started again just now.";
const NO_FLIGHT = "no flight is open, or it is still loading";

export class Game {
  private readonly infoFile: string;
  private readonly client = randomUUID();
  private game: string | undefined;
  private seen = 0;
  private met = false;

  private readonly look: string;
  private readonly choose: string;
  private token: string | undefined; // of the copy that we talk to
  private note: string | undefined;

  /**
   * `infoFile` is the name of the first copy's file. Each copy also has one of its own: bridge-5781.json beside bridge.json.
   * `look` is the tool that the AI is sent to when it must find out where it stands, `choose` the one that picks a copy.
   */
  constructor(infoFile = join(userDir(), "ai-bridge", "bridge.json"), look = "pioneer_status", choose = "pioneer_game") {
    this.infoFile = infoFile;
    this.look = look;
    this.choose = choose;
  }

  /** Remember what the AI has been given, so that the game does not say it again. */
  delivered(reply: Reply): void {
    for (const line of [...reply.player_messages ?? [], ...reply.events ?? [], ...reply.radio_messages ?? []]) this.seen = Math.max(this.seen, line.id);
  }

  async call(method: string, params: Record<string, unknown> = {}, timeoutS = 10, signal?: AbortSignal): Promise<Reply> {
    const info = await this.find();
    const reply = await this.post(info, { method, params, timeout: timeoutS, client: this.client, game: this.game, seen: this.seen }, timeoutS, signal);
    if (this.note) {
      reply.events = [{ id: 0, text: this.note }, ...reply.events ?? []];
      this.note = undefined;
    }
    this.met = true;
    if (reply.game && reply.game !== this.game) {
      this.game = reply.game;
      this.seen = 0;
    }
    if (reply.ok !== true) {
      this.delivered(reply);
      throw new GameError(withNews(String(reply.error ?? "The game gave no reason."), reply));
    }
    return reply;
  }

  /** A picture that this game has just made for the AI: src/Pictures.cpp in the game. Only such a file, whatever the game answers. */
  async picture(file: unknown): Promise<string> {
    if (typeof file !== "string" || !/^ai-\d{8}-\d{6}\.jpg$/.test(file)) throw new GameError("The game's answer has no picture in it.");
    try {
      return (await readFile(join(dirname(dirname(this.infoFile)), "screenshots", file))).toString("base64");
    } catch {
      throw new GameError(`The game took the picture ${file}, but it could not be read from the folder screenshots in the game's user folder.`);
    }
  }

  /** Lets another AI connect at once. */
  async bye(): Promise<void> {
    if (this.met) await this.call("bye", {}, 1).catch(() => undefined);
  }

  /** Every copy that is open. The one that we talk to is marked. */
  async copies(): Promise<Copy[]> {
    return (await this.open()).map((c) => c.copy);
  }

  /** Talk to this copy from now on. */
  async use(number: number): Promise<Copy> {
    const open = await this.open();
    const found = open.find((c) => c.copy.number === number);
    if (!found) throw new GameError(`No open copy of Pioneer has the number ${number}. Open: ${open.map((c) => c.copy.number).join(", ") || "none"}. Nothing was changed.`);
    if (found.info.token !== this.token) {
      if (open.some((c) => c.info.token === this.token)) await this.bye();
      this.bind(found.info);
    }
    return { ...found.copy, connected: true };
  }

  private bind(info: Info): void {
    this.token = info.token;
    this.game = undefined;
    this.seen = 0;
    this.met = false;
    this.note = undefined;
  }

  // The files are read for every call: the game may have been started again since, with another token.
  private async infos(): Promise<Info[]> {
    const folder = dirname(this.infoFile);
    const first = basename(this.infoFile);
    const own = new RegExp(`^${basename(first, ".json")}-\\d+\\.json$`);
    const names = (await readdir(folder).catch(() => [] as string[])).filter((n) => own.test(n)).sort();
    const found = new Map<string, Info>();
    for (const name of [first, ...names]) {
      try {
        const info: Info = JSON.parse(await readFile(join(folder, name), "utf8"));
        if (typeof info.token === "string" && !found.has(info.token)) found.set(info.token, info);
      } catch { /* no such file, or it is just being written */ }
    }
    return [...found.values()];
  }

  // Asks each copy who it is. One that has crashed left its file behind and does not answer.
  private async open(): Promise<{ info: Info; copy: Copy }[]> {
    const all = await Promise.all((await this.infos()).map(async (info) => {
      let flight: Copy["flight"];
      try {
        const reply = await this.post(info, { method: "hello", params: {}, timeout: 5, client: this.client }, 5);
        flight = reply.ok === true && reply.result ? reply.result : /no flight/.test(String(reply.error)) ? NO_FLIGHT : "an older version, which does not say more";
      } catch (error) {
        if (error instanceof GameError && (error.message === NOT_RUNNING || error.message.startsWith(RESTARTED))) return undefined;
        flight = error instanceof GameError ? error.message : "no answer";
      }
      const started = info.started ? new Date(info.started * 1000).toLocaleString("sv-SE").slice(0, 16) : undefined;
      return { info, copy: { number: info.port, started, ...(info.token === this.token ? { connected: true as const } : {}), flight } };
    }));
    return all.filter((c) => c !== undefined).sort((a, b) => a.copy.number - b.copy.number);
  }

  // Stays with the copy that it talks to as long as that one is open. With several others the player chooses, unless only one has a flight.
  private async find(): Promise<Info> {
    const infos = await this.infos();
    const mine = infos.find((i) => i.token === this.token);
    if (mine) return mine;
    if (infos.length < 2) {
      if (!infos[0]) throw new GameError(NOT_RUNNING);
      this.token = infos[0].token; // what we know of the flight stays: the game refuses orders that were meant for another one
      return infos[0];
    }
    const open = await this.open();
    if (!open.length) throw new GameError(NOT_RUNNING);
    const flying = open.filter((c) => c.copy.flight !== NO_FLIGHT);
    const one = open.length === 1 ? open[0] : flying.length === 1 ? flying[0] : undefined;
    if (!one) {
      throw new GameError(`${open.length} copies of Pioneer are open: ${JSON.stringify(open.map((c) => c.copy))}. Ask the player which one, unless you know it. ` +
        `The AI copilot window of each copy shows its number. Then call ${this.choose} with that number. Nothing was done.`);
    }
    this.token = one.info.token;
    if (open.length > 1) this.note = `${open.length} copies of Pioneer are open. You talk to number ${one.copy.number}, the only one with a flight. ${this.choose} shows the others`;
    return one.info;
  }

  private async post(info: Info, body: unknown, timeoutS: number, signal?: AbortSignal): Promise<any> {
    if (info.api !== API) {
      throw new GameError(`This copilot and this copy of Pioneer do not fit together (${API} and ${info.api}). Update the older one. Nothing was done.`);
    }
    const data = JSON.stringify(body);
    let answer: { status: number; text: string };
    try {
      answer = await new Promise((resolve, reject) => {
        // node:http and not fetch: fetch adds headers of a browser, and the game refuses browsers
        const req = request({
          host: "127.0.0.1", port: info.port, path: "/rpc", method: "POST", signal, timeout: (timeoutS + 10) * 1000,
          headers: { "Content-Type": "application/json", "Content-Length": Buffer.byteLength(data), "X-Pioneer-Token": info.token },
        }, (res) => {
          let text = "";
          res.setEncoding("utf8");
          res.on("data", (part) => { text += part; });
          res.on("end", () => resolve({ status: res.statusCode ?? 0, text }));
          res.on("error", reject);
        });
        req.on("timeout", () => req.destroy(new Error("timeout")));
        req.on("error", reject);
        req.end(data);
      });
    } catch (error) {
      if (signal?.aborted) throw error;
      if ((error as NodeJS.ErrnoException).code === "ECONNREFUSED") throw new GameError(NOT_RUNNING);
      throw new GameError(`The game stopped answering. The order may still be carried out: call ${this.look} before you repeat it.`);
    }
    if (answer.status === 401) throw new GameError(`${RESTARTED} Call ${this.look}. Nothing was done.`);
    try { return JSON.parse(answer.text); } catch { throw new GameError(`The game's answer could not be read. Call ${this.look} before you repeat the order.`); }
  }
}

/** The player's words and the news of the flight go along with every answer. */
export function news(reply: Reply): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  if (reply.memory) out.memory = reply.memory;
  if (reply.player_messages?.length) out.player_messages = reply.player_messages.map((m) => m.text);
  if (reply.events?.length) out.events = reply.events.map((e) => e.text);
  if (reply.radio_messages?.length) out.radio_messages = reply.radio_messages.map((m) => m.text);
  return out;
}

function withNews(text: string, reply: Reply): string {
  const extra = news(reply);
  return Object.keys(extra).length ? `${text}\n${JSON.stringify(extra)}` : text;
}

// Change log (oldest first)
// 2026-12-31 - cs81: picture(), which reads a picture of the game.
// 2026-12-31 - B-381: the radio messages.
