---
id: RPT-046
title: A stalled HTTP connection hangs the pipeline: fetch-prices.js has no timeout and the other fetchers never abort the request
type: bug
severity: medium
status: triaged
created: 2026-12-22
triaged: 2026-12-22
task-id: TSK-050
---

## Summary

If Yahoo or exchangerate-api.com accepts a connection and never answers, the Node fetch scripts do not exit.

- `scripts/fetch-prices.js:63-78`: `httpsGet()` has no timeout, so the first stalled request blocks the script.
- `scripts/update-portfolio.js:105` and `scripts/fetch-history.js:68`: a timer rejects the promise after 10 s and 15 s, but the request is never destroyed. The script finishes its work, then the open socket keeps the process alive.

`session.sh` and `daily-update.sh` wrap only the Claude call in `timeout` (`session.sh:218`, `daily-update.sh:187`), so the shell step waits as long as the process does.

## Reproduction

Scratch copy, with `https.get` redirected by a preload to a local TCP server that accepts connections and never replies. Each script ran under a `timeout` limit; exit 124 means it was still running and was killed:

```
prices exit=124 after 25s (limit 25s)
Fetching current prices...

portfolio exit=124 after 58s (limit 58s)
[DRY RUN] Would save to: .../data/2026-12-22.json

history exit=124 after 30s (limit 30s)
  SAP: ERROR - Timeout
Done: 0 fetched, 0 cached, 1 errors
```

`update-portfolio.js` and `fetch-history.js` had already printed their final line when they were killed.

## Impact

The fetch steps are the first in every session and in the close. A hang is not a failure, so the `|| { send_tg ...; exit 1; }` handlers in `daily-update.sh` never run and no alert is sent. The run ends only when the socket closes or something outside this repo kills it.

## Not covered elsewhere

TSK-014 covers fetches that fail and return. This report covers fetches that never return.

## Suggested direction

Abort the request itself on timeout (for example `req.destroy()` or `AbortSignal.timeout()` with native fetch) in all three scripts.
