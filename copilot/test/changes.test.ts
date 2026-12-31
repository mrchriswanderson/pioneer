// What pioneer_wait leaves out, and what it must never leave out.
import assert from "node:assert/strict";
import { test } from "node:test";
import { Changes } from "../src/changes.ts";

const flying = {
  game_date: "3227-02-07 20:00", ai_may_fly: true, ship: { name: "A", hull_percent: 100, fuel_percent: 90 },
  program: { action: "dock", target: { name: "Port", handle: "body:1" }, distance_km: 500 }, standing_order: { if_attacked: "escape" },
};

test("the first answer in a game is whole, also after another game was loaded", () => {
  const changes = new Changes();
  assert.deepEqual(changes.tell("g1", flying), flying);
  assert.deepEqual(changes.tell("g2", flying), flying);
});

test("when only the clock went on, it says so in a few words", () => {
  const changes = new Changes();
  changes.saw("g1", flying);
  assert.deepEqual(changes.tell("g1", structuredClone({ ...flying, game_date: "later" })), { game_date: "later", nothing_changed: true });
});

test("only the values that changed, compared with the answer before", () => {
  const changes = new Changes();
  changes.saw("g1", flying);
  const hit = { ...flying, ship: { ...flying.ship, hull_percent: 60 }, program: { ...flying.program, distance_km: 400 } };
  assert.deepEqual(changes.tell("g1", hit).changed, { ship: { hull_percent: 60 }, program: { distance_km: 400 } });
  assert.equal(changes.tell("g1", hit).nothing_changed, true);
  assert.deepEqual(changes.tell("g1", flying).changed, { ship: { hull_percent: 100 }, program: { distance_km: 500 } });
});

test("a new thing comes whole, and a thing that is gone is named", () => {
  const changes = new Changes();
  changes.saw("g1", flying);
  const { program, ...rest } = flying;
  const ended = changes.tell("g1", { ...rest, last_program: { ...program, state: "reached" } });
  assert.deepEqual(ended.changed, { last_program: { ...program, state: "reached" } });
  assert.deepEqual(ended.gone, ["program"]);
  // another program, with the same distance: all of it, so that nobody mixes the two
  changes.saw("g1", flying);
  const orbit = { action: "orbit", target: { name: "Moon", handle: "body:2" }, distance_km: 500 };
  assert.deepEqual(changes.tell("g1", { ...flying, program: orbit }).changed, { program: orbit });
  // a value that is missing now: the whole group
  changes.saw("g1", { ...flying, place: { near: "Moon", height_km: 3 } });
  assert.deepEqual(changes.tell("g1", { ...flying, place: { near: "Moon" } }).changed, { place: { near: "Moon" } });
});

test("lists come whole, and what only 'all' brings is not called gone", () => {
  const changes = new Changes();
  changes.saw("g1", { ...flying, places: [1], cargo: [], ships_near: [{ name: "B" }] }, true);
  assert.deepEqual(changes.tell("g1", { ...flying, ships_near: [{ name: "B" }] }).changed, { ships_near: [{ name: "B" }] });
  const two = [{ name: "B" }, { name: "C" }];
  assert.deepEqual(changes.tell("g1", { ...flying, ships_near: two }).changed, { ships_near: two });
  assert.deepEqual(changes.tell("g1", flying).gone, ["ships_near"]);
});

test("the older radio messages of pioneer_status are not reported as gone", () => {
  const changes = new Changes();
  changes.saw("g1", { ...flying, radio_heard: ["10:00 Port: Welcome"] });
  assert.equal(changes.tell("g1", flying).nothing_changed, true);
});
