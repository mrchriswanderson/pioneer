// The handbook for the first officer, the player's AI (business-brain/), and the personality that the player has chosen. It only reads.
// The setting PIONEER_CAPTAIN and the page captain-brief keep their old names, because players' settings and links use them.
import { readdir, readFile, realpath } from "node:fs/promises";
import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { basename, isAbsolute, join, resolve, sep } from "node:path";

// The download has the folder inside the copilot. In the source code it lies next to it.
const HERE = [join(import.meta.dirname, "..", "business-brain"), join(import.meta.dirname, "..", "..", "business-brain")];
const LONGEST = 40_000; // characters

export class HandbookError extends Error {}

export class Handbook {
  readonly folder: string;
  readonly captain: string;

  constructor(folder = HERE.find((f) => existsSync(f)) ?? HERE[0]!, captain = process.env["PIONEER_CAPTAIN"]?.trim() || "quill") {
    this.folder = folder;
    this.captain = captain;
  }

  /** All pages by their name, such as "work/ship-care". Files for the makers of the handbook stay out. */
  private async files(): Promise<Map<string, string>> {
    const found = new Map<string, string>();
    let names: string[];
    try { names = await readdir(this.folder, { recursive: true }); } catch {
      throw new HandbookError("The handbook is not in this copy of the copilot. Fly without it.");
    }
    for (const name of names.map((n) => n.split(sep).join("/")).sort()) {
      if (!name.endsWith(".md") || /(^|\/)(README|AGENTS|CLAUDE|_template)\.md$|^storyteller|^guides\//.test(name)) continue;
      found.set(name.slice(0, -3), join(this.folder, name));
    }
    return found;
  }

  /** PIONEER_CAPTAIN is a name from personalities/, or the path of the player's own .md file. */
  private async captainFile(pages: Map<string, string>): Promise<string> {
    const known = pages.get(`personalities/${this.captain}`);
    if (known) return known;
    const path = this.captain.startsWith("~/") ? join(homedir(), this.captain.slice(2)) : this.captain;
    if (!isAbsolute(path) || !path.endsWith(".md")) {
      const names = [...pages.keys()].filter((p) => p.startsWith("personalities/")).map((p) => basename(p));
      throw new HandbookError(`PIONEER_CAPTAIN is '${this.captain}'. It has to be one of ${names.join(", ")}, or the full path of a .md file. Tell the player, and fly without a personality.`);
    }
    return path;
  }

  async list() {
    const pages = [];
    for (const [page, file] of await this.files()) {
      const about = /^description:\s*(.+)$/m.exec(await readFile(file, "utf8"))?.[1] ?? "";
      pages.push({ page, about });
    }
    return { read_first: ["captain-brief", "first-officer"], first_officer: this.captain, pages: [{ page: "first-officer", about: "Who you are: the personality that the player has chosen" }, ...pages] };
  }

  async read(page: string) {
    const pages = await this.files();
    const own = page === "first-officer" || page === "captain"; // "captain" was its name until r3.1
    const file = own ? await this.captainFile(pages) : pages.get(page.replace(/\.md$/, ""));
    if (!file) throw new HandbookError(`There is no page '${page}'. Call pioneer_handbook without 'page' for the list.`);
    let words: string;
    try {
      const real = await realpath(file);
      // A link must not lead out of the folder, or from the first officer's file to something that is no text page
      if (!real.endsWith(".md") || (!own && !real.startsWith(await realpath(resolve(this.folder)) + sep))) throw new Error("outside");
      words = await readFile(real, "utf8");
    } catch { throw new HandbookError(own ? "The first officer's file cannot be read. Tell the player, and fly without a personality." : `The page '${page}' cannot be read.`); }
    return { page, text: words.replace(/^---\n[\s\S]*?\n---\n+/, "").slice(0, LONGEST) };
  }
}
