// Reference: evaluating a feature flag for one user. The rollout must be deterministic (the same user
// always gets the same answer, on every server and SDK) and stable when the percentage grows (users who
// had the flag at 10% still have it at 20%). Both come from hashing "flagKey.userId" to a number in [0, 1).
import { createHash } from 'node:crypto';

export type Operator = 'equals' | 'not_equals' | 'contains' | 'in' | 'gt' | 'lt' | 'is_set';
export interface Condition { property: string; operator: Operator; value?: string | number | Array<string | number> }
export interface ReleaseGroup { conditions: Condition[]; rolloutPercent: number }   // all conditions must match
export interface Variant { key: string; weight: number }                           // weights sum to 100

export interface Flag {
  key: string;
  active: boolean;
  groups: ReleaseGroup[];                 // the first matching group decides
  variants?: Variant[];                   // multivariate (A/B tests); otherwise boolean
}

export type Properties = Record<string, string | number | boolean | null | undefined>;
export type Evaluation = { enabled: false; reason: string } | { enabled: true; variant: string | null; reason: string };

/** A stable number in [0, 1) for a user and a salt. 15 hex digits = 60 bits, exactly representable. */
export function bucket(salt: string, distinctId: string): number {
  const hex = createHash('sha1').update(`${salt}.${distinctId}`).digest('hex').slice(0, 15);
  return parseInt(hex, 16) / 0x1000000000000000;
}

function matches(condition: Condition, properties: Properties): boolean {
  const actual = properties[condition.property];
  if (condition.operator === 'is_set') return actual !== undefined && actual !== null;
  if (actual === undefined || actual === null) return false;
  const expected = condition.value;
  switch (condition.operator) {
    case 'equals': return String(actual).toLowerCase() === String(expected).toLowerCase();
    case 'not_equals': return String(actual).toLowerCase() !== String(expected).toLowerCase();
    case 'contains': return String(actual).toLowerCase().includes(String(expected).toLowerCase());
    case 'in': return Array.isArray(expected) && expected.map(String).includes(String(actual));
    case 'gt': return Number(actual) > Number(expected);
    case 'lt': return Number(actual) < Number(expected);
  }
}

function pickVariant(flag: Flag, distinctId: string): string | null {
  if (!flag.variants?.length) return null;
  // A separate salt, so the variant split is independent of who is in the rollout.
  const point = bucket(`${flag.key}.variant`, distinctId) * 100;
  let edge = 0;
  for (const variant of flag.variants) {
    edge += variant.weight;
    if (point < edge) return variant.key;
  }
  return flag.variants.at(-1)!.key;
}

export function evaluate(flag: Flag, distinctId: string, properties: Properties): Evaluation {
  if (!flag.active) return { enabled: false, reason: 'Flag is off' };
  for (const [index, group] of flag.groups.entries()) {
    if (!group.conditions.every((condition) => matches(condition, properties))) continue;
    if (bucket(flag.key, distinctId) * 100 >= group.rolloutPercent) {
      return { enabled: false, reason: `Matched group ${index + 1} but outside its ${group.rolloutPercent}% rollout` };
    }
    return { enabled: true, variant: pickVariant(flag, distinctId), reason: `Matched group ${index + 1}` };
  }
  return { enabled: false, reason: 'No group matched' };
}
