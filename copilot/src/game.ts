// The link to the game: JSON over HTTP to the small web server inside the game. It listens on this computer only and wants
// the token that the game writes anew at every start.
import { randomUUID } from "node:crypto";
import { existsSync } from "node:fs";
import { readFile } from "node:fs/promises";
import { request } from "node:http";
import { homedir, platform } from "node:os";
import { join } from "node:path";

const API = 1;

export type Line = { id: number; text: string };
export type Reply = {
  game: string; busy: boolean; result?: Record<string, unknown>;
  player_messages: Line[]; events: Line[]; memory?: Record<string, unknown>;
};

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

export class Game {
  private readonly infoFile: string;
  private readonly client = randomUUID();
  private game: string | undefined;
  private seen = 0;
  private met = false;

  private readonly look: string;

  /** `look` is the tool that the AI is sent to when it must find out where it stands. */
  constructor(infoFile = join(userDir(), "ai-bridge", "bridge.json"), look = "pioneer_status") {
    this.infoFile = infoFile;
    this.look = look;
  }

  /** Remember what the AI has been given, so that the game does not say it again. */
  delivered(reply: Reply): void {
    for (const line of [...reply.player_messages ?? [], ...reply.events ?? []]) this.seen = Math.max(this.seen, line.id);
  }

  async call(method: string, params: Record<string, unknown> = {}, timeoutS = 10, signal?: AbortSignal): Promise<Reply> {
    const reply = await this.post({ method, params, timeout: timeoutS, client: this.client, game: this.game, seen: this.seen }, timeoutS, signal);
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

  /** Lets another AI connect at once. */
  async bye(): Promise<void> {
    if (this.met) await this.call("bye", {}, 1).catch(() => undefined);
  }

  // The file is read for every call: the game may have been started again since, with another token.
  private async post(body: unknown, timeoutS: number, signal?: AbortSignal): Promise<any> {
    let info: { port: number; token: string; api: number };
    try { info = JSON.parse(await readFile(this.infoFile, "utf8")); } catch { throw new GameError(NOT_RUNNING); }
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
    if (answer.status === 401) throw new GameError(`The game was started again just now. Call ${this.look}. Nothing was done.`);
    try { return JSON.parse(answer.text); } catch { throw new GameError(`The game's answer could not be read. Call ${this.look} before you repeat the order.`); }
  }
}

/** The player's words and the news of the flight go along with every answer. */
export function news(reply: Reply): Record<string, unknown> {
  const out: Record<string, unknown> = {};
  if (reply.memory) out.memory = reply.memory;
  if (reply.player_messages?.length) out.player_messages = reply.player_messages.map((m) => m.text);
  if (reply.events?.length) out.events = reply.events.map((e) => e.text);
  return out;
}

function withNews(text: string, reply: Reply): string {
  const extra = news(reply);
  return Object.keys(extra).length ? `${text}\n${JSON.stringify(extra)}` : text;
}
