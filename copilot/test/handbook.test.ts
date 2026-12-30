// The handbook: which pages it shows, and what it refuses to read.
import assert from "node:assert/strict";
import { mkdtemp, symlink, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { Handbook, HandbookError } from "../src/handbook.ts";

test("the list has the brief and the chosen first officer, and nothing for the makers", async () => {
  const list = await new Handbook().list();
  const names = list.pages.map((p) => p.page);
  assert.ok(names.includes("captain-brief") && names.includes("work/ship-care") && names[0] === "first-officer");
  assert.ok(!names.some((n) => /README|CLAUDE|AGENTS|_template|guides/.test(n)));
  assert.ok(list.pages.every((p) => p.about.length > 10));
});

test("a page comes without its front matter", async () => {
  const page = await new Handbook().read("captain-brief");
  assert.match(page.text, /^# The first officer's brief/);
});

test("the first officer is a name, or the player's own file, and the old page name still works", async () => {
  for (const page of ["first-officer", "captain"]) assert.match((await new Handbook(undefined, "wren").read(page)).text, /Wren/);
  const mine = join(await mkdtemp(join(tmpdir(), "captain-")), "mine.md");
  await writeFile(mine, "I am Mine.");
  assert.equal((await new Handbook(undefined, mine).read("first-officer")).text, "I am Mine.");
  await assert.rejects(new Handbook(undefined, "nobody").read("first-officer"), /one of brakk/);
});

test("it reads nothing else", async () => {
  const dir = await mkdtemp(join(tmpdir(), "captain-"));
  await writeFile(join(dir, "secret.txt"), "secret");
  await symlink(join(dir, "secret.txt"), join(dir, "looks-fine.md"));
  await assert.rejects(new Handbook(undefined, join(dir, "secret.txt")).read("first-officer"), HandbookError);
  await assert.rejects(new Handbook(undefined, join(dir, "looks-fine.md")).read("first-officer"), HandbookError);
  await assert.rejects(new Handbook(dir).read("looks-fine"), HandbookError);
  for (const page of ["../README", "/etc/hosts", "../copilot/README.md", "guides/for-developers"]) await assert.rejects(new Handbook().read(page), HandbookError);
});
