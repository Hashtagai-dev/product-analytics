// Reference: an ordered funnel ("viewed pricing → started signup → completed signup") within a
// conversion window. For each person we find the furthest step reached in order, where every step happens
// after the previous one and the whole sequence fits inside the window that starts at step 1.
// A person who restarts the funnel gets the best attempt, not the first one.
export interface Event { distinctId: string; event: string; timestamp: number }
export interface StepResult { step: string; count: number; conversionFromStart: number; conversionFromPrevious: number; medianTimeFromPreviousMs: number | null }

/** The furthest step (1-based) and the step times of the best attempt for one person's sorted events. */
export function furthestStep(events: Event[], steps: string[], windowMs: number): { reached: number; times: number[] } {
  let best = { reached: 0, times: [] as number[] };
  for (const [i, start] of events.entries()) {
    if (start.event !== steps[0]) continue;
    const times = [start.timestamp];
    for (const next of events.slice(i + 1)) {
      if (next.timestamp - start.timestamp > windowMs) break;
      if (times.length < steps.length && next.event === steps[times.length] && next.timestamp >= times.at(-1)!) {
        times.push(next.timestamp);
      }
    }
    if (times.length > best.reached) best = { reached: times.length, times };
    if (best.reached === steps.length) break;
  }
  return best;
}

const median = (values: number[]) => {
  if (values.length === 0) return null;
  const sorted = [...values].sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
};

export function funnel(events: Event[], steps: string[], windowMs: number): StepResult[] {
  const byPerson = new Map<string, Event[]>();
  for (const event of events) {
    if (!steps.includes(event.event)) continue;
    const list = byPerson.get(event.distinctId) ?? [];
    list.push(event);
    byPerson.set(event.distinctId, list);
  }

  const reachedCounts = new Array<number>(steps.length).fill(0);
  const durations = steps.map(() => [] as number[]);
  for (const personEvents of byPerson.values()) {
    personEvents.sort((a, b) => a.timestamp - b.timestamp);
    const { reached, times } = furthestStep(personEvents, steps, windowMs);
    for (let s = 0; s < reached; s++) {
      reachedCounts[s]++;
      if (s > 0) durations[s].push(times[s] - times[s - 1]);
    }
  }

  return steps.map((step, s) => ({
    step,
    count: reachedCounts[s],
    conversionFromStart: reachedCounts[0] ? reachedCounts[s] / reachedCounts[0] : 0,
    conversionFromPrevious: s === 0 ? 1 : reachedCounts[s - 1] ? reachedCounts[s] / reachedCounts[s - 1] : 0,
    medianTimeFromPreviousMs: s === 0 ? null : median(durations[s]),
  }));
}
