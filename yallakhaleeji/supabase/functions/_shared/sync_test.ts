import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import { EMPTY_PROGRESS, type ProgressEvent, replay } from "./sync.ts";

const t = (minute: number) => new Date(Date.UTC(2027, 4, 3, 9, minute)).toISOString();

const events: ProgressEvent[] = [
  { id: "e1", type: "lesson_completed", item_id: "sv_01", client_ts: t(1), payload: { score: 62 } },
  { id: "e2", type: "step_answered", item_id: "st_1", client_ts: t(2), payload: { correct: false, attempt: 1 } },
  { id: "e3", type: "step_answered", item_id: "st_1", client_ts: t(3), payload: { correct: true, attempt: 2 } },
  { id: "e4", type: "lesson_completed", item_id: "sv_01", client_ts: t(9), payload: { score: 88 } },
  { id: "e5", type: "lesson_completed", item_id: "sv_01", client_ts: t(5), payload: { score: 70 } },
  {
    id: "e6",
    type: "review_graded",
    item_id: "ph_1",
    client_ts: t(4),
    payload: { due_at: "2027-05-04", interval_days: 1, ease: 2.5, lapses: 1 },
  },
  {
    id: "e7",
    type: "review_graded",
    item_id: "ph_1",
    client_ts: t(8),
    payload: { due_at: "2027-05-06", interval_days: 3, ease: 2.5, lapses: 1 },
  },
  { id: "e8", type: "lesson_completed", item_id: "dr_01", client_ts: t(7), payload: {} },
];

const shuffled = (seed: number) => {
  const copy = [...events];
  let s = seed;
  for (let i = copy.length - 1; i > 0; i--) {
    s = (s * 1103515245 + 12345) % 2147483648;
    const j = s % (i + 1);
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
};

Deno.test("latest event wins per item; lesson score is the best, attempts are counted", () => {
  const state = replay(EMPTY_PROGRESS, events);
  assertEquals(state.lessons["sv_01"], {
    ts: Date.parse(t(9)),
    event_id: "e4",
    completed_at: t(9),
    best_score: 88,
    attempts: 3,
  });
  assertEquals(state.lessons["dr_01"].best_score, null);
  assertEquals(state.lessons["dr_01"].attempts, 1);
  assertEquals(state.steps["st_1"], { ts: Date.parse(t(3)), event_id: "e3", correct: true, attempt: 2 });
  assertEquals(state.reviews["ph_1"].due_at, "2027-05-06");
  assertEquals(state.reviews["ph_1"].interval_days, 3);
  assertEquals(state.applied.size, 8);
});

Deno.test("idempotent: replaying the same batch changes nothing", () => {
  const once = replay(EMPTY_PROGRESS, events);
  assertEquals(replay(once, events), once);
  assertEquals(replay(EMPTY_PROGRESS, [...events, ...events]), once);
});

Deno.test("commutative: any arrival order and any batching gives the same state", () => {
  const expected = replay(EMPTY_PROGRESS, events);
  for (const seed of [1, 2, 3, 4, 5]) {
    const order = shuffled(seed);
    assertEquals(replay(EMPTY_PROGRESS, order), expected);
    const split = seed + 1;
    assertEquals(replay(replay(EMPTY_PROGRESS, order.slice(0, split)), order.slice(split)), expected);
  }
});

Deno.test("an older event arriving late does not overwrite a newer one", () => {
  const newer = replay(EMPTY_PROGRESS, [events[2]]);
  const after = replay(newer, [events[1]]);
  assertEquals(after.steps["st_1"].correct, true);
  assertEquals(after.applied.has("e2"), true);
});

Deno.test("equal timestamps break ties on event id, in either order", () => {
  const a: ProgressEvent = {
    id: "a",
    type: "step_answered",
    item_id: "s",
    client_ts: t(1),
    payload: { correct: true, attempt: 1 },
  };
  const b: ProgressEvent = {
    id: "b",
    type: "step_answered",
    item_id: "s",
    client_ts: t(1),
    payload: { correct: false, attempt: 2 },
  };
  assertEquals(replay(EMPTY_PROGRESS, [a, b]).steps["s"].event_id, "b");
  assertEquals(replay(EMPTY_PROGRESS, [b, a]).steps["s"].event_id, "b");
});

Deno.test("a device clock far in the future is pulled back to server time", () => {
  const now = new Date(t(10));
  const wrongClock: ProgressEvent = {
    id: "future",
    type: "step_answered",
    item_id: "st_1",
    client_ts: "2031-01-01T00:00:00Z",
    payload: { correct: false, attempt: 1 },
  };
  const state = replay(EMPTY_PROGRESS, [wrongClock], { now });
  assertEquals(state.steps["st_1"].ts, now.getTime());

  // Small skew is kept as reported.
  const slightlyAhead: ProgressEvent = { ...wrongClock, id: "ahead", client_ts: t(12) };
  assertEquals(replay(EMPTY_PROGRESS, [slightlyAhead], { now }).steps["st_1"].ts, Date.parse(t(12)));
});

Deno.test("the input state is not mutated", () => {
  const before = replay(EMPTY_PROGRESS, events.slice(0, 3));
  const snapshot = structuredClone({ ...before, applied: [...before.applied] });
  replay(before, events.slice(3));
  assertEquals({ ...before, applied: [...before.applied] }, snapshot);
  assertEquals(EMPTY_PROGRESS.applied.size, 0);
});

Deno.test("an unparseable timestamp is rejected", () => {
  const bad = { ...events[0], id: "bad", client_ts: "yesterday" };
  assertThrows(() => replay(EMPTY_PROGRESS, [bad]), RangeError);
});
