---
id: TSK-050
title: Fix: A stalled HTTP connection hangs the pipeline: fetch-prices.js has no timeout and the other fetchers never abort the request
status: pending
priority: P3
tags: []
created: 2026-12-22
source: report/RPT-046
depends-on: []
---

# Fix: A stalled HTTP connection hangs the pipeline: fetch-prices.js has no timeout and the other fetchers never abort the request

## Description

See RPT-046 for the stalled-server reproduction. `scripts/fetch-prices.js:63-78` has no timeout. `scripts/update-portfolio.js:105` and `scripts/fetch-history.js:68` reject on a timer but leave the socket open, so the process never exits.

Related: TSK-014 decides what fetch-prices.js does when every fetch fails; a timed-out request should follow that same path.

## Acceptance Criteria

- [ ] fetch-prices.js, update-portfolio.js and fetch-history.js abort the underlying request on timeout, not only the promise
- [ ] Against a local server that accepts connections and never replies, each script exits on its own within its summed request timeouts
- [ ] A response that stalls after the headers is also aborted
- [ ] Successful fetches give the same output as before
- [ ] No new dependency; node --check passes and validate-data.js passes after the change

## Notes

## Learnings

## Progress Log

- [2026-12-22] Created