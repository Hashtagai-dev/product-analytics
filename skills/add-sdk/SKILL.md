---
name: add-sdk
description: Add a client SDK to the product analytics platform (e.g. React Native, Flutter, Python, Go, iOS) - capture with batching and retry, anonymous and identified ids, super properties, opt-out, feature flags with local evaluation that pass the shared test vectors, and docs.
---

# Add an SDK

1. **Capture:** a queue in memory (and on disk for mobile); flush every N events or T seconds;
   batch `POST /batch`; retry with backoff on network/5xx; drop on 4xx; a max queue size; a
   flush on app background/exit; the SDK-generated `uuid` per event (for dedup).
2. **Identity:** a generated anonymous id persisted; `identify(userId, $set)` sends
   `$identify` with the anonymous id; `reset()` on logout makes a new anonymous id.
3. **Properties:** the library name/version, the OS, the app version, the super properties
   (`register`), the session id.
4. **Privacy:** `opt_out_capturing()`, the consent start mode, no automatic capture of
   input values.
5. **Flags:**
   - client SDKs: `/decide` + a cache + the change listeners;
   - server SDKs: the local evaluation using the `flags-core` algorithm → **must pass
     `packages/flags-core/vectors.json`**;
   - `$feature_flag_called` once per flag per session.
6. **Never throw into the host app:** catch everything, log in debug mode only.
7. **Docs:** install, init, capture, identify, flags, opt-out, troubleshooting.
