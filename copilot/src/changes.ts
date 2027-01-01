// What is new in the ship's status since the AI last saw it. Most of a status stays the same during a flight, and every word that
// the AI reads again fills its memory. So pioneer_wait tells only the changes, and pioneer_status the whole.
type Fields = Record<string, unknown>;

const isFields = (value: unknown): value is Fields => typeof value === "object" && value !== null && !Array.isArray(value);
const same = (a: unknown, b: unknown): boolean =>
  isFields(a) && isFields(b) ? Object.keys(a).length === Object.keys(b).length && Object.keys(a).every((k) => k in b && same(a[k], b[k])) :
  Array.isArray(a) && Array.isArray(b) ? a.length === b.length && a.every((v, i) => same(v, b[i])) : a === b;

// The clock always goes on, so it is no news. It is told, but beside the changes
const CLOCK = "game_date";
// Only 'all: true' brings these. A wait does not, and that does not mean that they are gone
const ONLY_WITH_ALL = ["places", "cargo", "ships_near", "on_the_screen", "on_board", "standing"];

// Only pioneer_status brings the older messages
const ONLY_STATUS = ["radio_heard"];

export class Changes {
  private seen: { game: string; status: Fields } | undefined;

  /** The AI has been given this whole status. */
  saw(game: string, status: Fields, all = false): void {
    this.seen = { game, status: Object.fromEntries(Object.entries(status).filter(([key]) => !ONLY_STATUS.includes(key) && !(all && ONLY_WITH_ALL.includes(key)))) };
  }

  /** The answer for the AI: the whole status the first time in a game, then what has changed. It counts as seen from now on. */
  tell(game: string, status: Fields): Fields {
    const before = this.seen?.game === game ? this.seen.status : undefined;
    this.saw(game, status);
    if (!before) return status;
    const changed: Fields = {};
    for (const [key, value] of Object.entries(status)) {
      if (key !== CLOCK && !same(value, before[key])) changed[key] = inside(before[key], value);
    }
    const gone = Object.keys(before).filter((key) => !(key in status));
    return {
      [CLOCK]: status[CLOCK],
      ...(Object.keys(changed).length ? { changed } : {}),
      ...(gone.length ? { gone } : {}),
      ...(Object.keys(changed).length || gone.length ? {} : { nothing_changed: true }),
    };
  }
}

// Of a group of fields only the new values. When one of them is missing now, or the group is about another thing, the whole group
function inside(before: unknown, now: unknown): unknown {
  if (!isFields(before) || !isFields(now) || Object.keys(before).some((key) => !(key in now))) return now;
  if (["action", "name", "handle"].some((key) => before[key] !== now[key])) return now;
  return Object.fromEntries(Object.entries(now).filter(([key, value]) => !same(value, before[key])).map(([key, value]) => [key, inside(before[key], value)]));
}

// Change log (oldest first)
// 2026-12-31 - First version, for B-374.
// 2026-12-31 - B-381: radio_heard.
