// Progress sync (SPEC §8 "Sync rules"). The app records progress as
// append-only events with client UUIDs and timestamps; the server replays
// them idempotently and the latest event wins for each item.
//
// `replay` is a pure reducer with two properties the offline design relies on:
//   * idempotent  — replaying a batch again (a retried upload) changes nothing;
//   * commutative — batches may arrive in any order and from several devices.
// It gets them by deduplicating on the event id and by ordering events on
// (client_ts, id) rather than on arrival.

export type ProgressEventType = "lesson_completed" | "step_answered" | "review_graded";

interface BaseEvent {
  /** UUID generated on the device; the primary key of progress_events. */
  id: string;
  /** Lesson id, step id or phrase id, by type. */
  item_id: string;
  /** Device clock, ISO 8601. */
  client_ts: string;
}

export interface LessonCompletedEvent extends BaseEvent {
  type: "lesson_completed";
  payload: { score?: number };
}

export interface StepAnsweredEvent extends BaseEvent {
  type: "step_answered";
  payload: { correct: boolean; attempt: number };
}

/** The schedule is computed on the device (SPEC F8); the event carries the result. */
export interface ReviewGradedEvent extends BaseEvent {
  type: "review_graded";
  payload: { due_at: string; interval_days: number; ease: number; lapses: number };
}

export type ProgressEvent = LessonCompletedEvent | StepAnsweredEvent | ReviewGradedEvent;

/** Position of an event in the per-item order: client time, then id as tie-break. */
interface Stamp {
  ts: number;
  event_id: string;
}

/** Mirrors a row of lesson_progress. */
export interface LessonState extends Stamp {
  completed_at: string;
  best_score: number | null;
  attempts: number;
}

export interface StepState extends Stamp {
  correct: boolean;
  attempt: number;
}

/** Mirrors a row of review_items. */
export interface ReviewState extends Stamp {
  due_at: string;
  interval_days: number;
  ease: number;
  lapses: number;
}

export interface ProgressState {
  lessons: Readonly<Record<string, LessonState>>;
  steps: Readonly<Record<string, StepState>>;
  reviews: Readonly<Record<string, ReviewState>>;
  /** Ids of every event already folded in. */
  applied: ReadonlySet<string>;
}

export const EMPTY_PROGRESS: ProgressState = {
  lessons: {},
  steps: {},
  reviews: {},
  applied: new Set(),
};

export interface ReplayOptions {
  /**
   * Server time. Device clocks on cheap phones drift, and a clock set far in
   * the future would otherwise win every later comparison, so timestamps
   * beyond `now + maxFutureSkewMs` are pulled back to `now`.
   */
  now?: Date;
  maxFutureSkewMs?: number;
}

const DEFAULT_SKEW_MS = 5 * 60 * 1000;

function isNewer(candidate: Stamp, current: Stamp | undefined): boolean {
  if (current === undefined) return true;
  if (candidate.ts !== current.ts) return candidate.ts > current.ts;
  return candidate.event_id > current.event_id;
}

function clampedTime(event: ProgressEvent, options: ReplayOptions): number {
  const ts = Date.parse(event.client_ts);
  if (Number.isNaN(ts)) throw new RangeError(`event ${event.id}: invalid client_ts`);
  if (options.now === undefined) return ts;
  const now = options.now.getTime();
  return ts > now + (options.maxFutureSkewMs ?? DEFAULT_SKEW_MS) ? now : ts;
}

/**
 * Folds events into the state. Events whose id was already applied are skipped.
 *
 * Latest-event-wins applies to the snapshot fields (completion time, step
 * answer, review schedule). Two lesson fields are accumulations by definition
 * and merge accordingly: `best_score` is the maximum and `attempts` the count
 * of completion events.
 */
export function replay(
  state: ProgressState,
  events: readonly ProgressEvent[],
  options: ReplayOptions = {},
): ProgressState {
  const lessons = { ...state.lessons };
  const steps = { ...state.steps };
  const reviews = { ...state.reviews };
  const applied = new Set(state.applied);

  for (const event of events) {
    if (applied.has(event.id)) continue;
    applied.add(event.id);

    const ts = clampedTime(event, options);
    const stamp: Stamp = { ts, event_id: event.id };

    switch (event.type) {
      case "lesson_completed": {
        const current = lessons[event.item_id];
        const latest = isNewer(stamp, current) ? stamp : current;
        const scores = [current?.best_score, event.payload.score].filter((s) => typeof s === "number");
        lessons[event.item_id] = {
          ...latest,
          completed_at: new Date(latest.ts).toISOString(),
          best_score: scores.length === 0 ? null : Math.max(...scores),
          attempts: (current?.attempts ?? 0) + 1,
        };
        break;
      }
      case "step_answered":
        if (isNewer(stamp, steps[event.item_id])) {
          steps[event.item_id] = { ...stamp, correct: event.payload.correct, attempt: event.payload.attempt };
        }
        break;
      case "review_graded":
        if (isNewer(stamp, reviews[event.item_id])) {
          reviews[event.item_id] = { ...stamp, ...event.payload };
        }
        break;
    }
  }

  return { lessons, steps, reviews, applied };
}
