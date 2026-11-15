import { withTimeout } from "../reliability/async"

/** Settle a promise as `[error, value]` without throwing (Go-style). */
export async function to<T>(
  promise: Promise<T>,
): Promise<[Error | null, T | undefined]> {
  try {
    return [null, await promise]
  } catch (err) {
    return [err instanceof Error ? err : new Error(String(err)), undefined]
  }
}

/** Like `to`, but reject (as an error tuple) if `promise` exceeds `timeoutMs`. */
export async function tot<T>(
  promise: Promise<T>,
  timeoutMs = 5000,
  what = "operation",
): Promise<[Error | null, T | undefined]> {
  return to(withTimeout(promise, timeoutMs, what))
}
