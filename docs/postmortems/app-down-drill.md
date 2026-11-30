 # Postmortem: Deliberate app-down drill (Phase 10, Drill 1)

**Date:** 30 November 2026  
**Severity:** 2 (degraded — drill, single service down)  
**Duration:** ~4 minutes outage; recovered in under 1 minute after detection  
**Detected by:** Monitoring (AppDown alert, Alertmanager email)

## What happened

As part of Phase 10 incident drills, the app container was deliberately stopped
(`docker compose stop app`) to test the full detection → response → recovery loop
end to end. Users would have seen the app unreachable for the duration.

## Timeline (with times)

- 13:56:41 — Baseline verified: all five containers Up, health ok
- 13:57:04 — Outage begins (`stop app`)
- 13:57:54 — Prometheus detects: AppDown enters `pending` (visible in the alert's
	`activeAt` timestamp)
- 14:00 — FIRING email arrives. Time-to-detect from outage: ~3 minutes
- ~14:01 — Recovery: `docker compose start app`, health ok. Time-to-recover after
	the page: under 1 minute
- 14:05 — RESOLVED email arrives (5m group_interval, as configured)

## Root cause

Not applicable — this was a deliberate drill. The process risk it exposed:
the responder fixed the issue from memory without opening the runbook.

## What fixed it

Container restart. Nothing structural needed — the drill was a test, and the
alerting, escalation, and recovery paths all behaved as designed.

## What we learned

- The alert lifecycle works exactly as configured: pending (2m) → firing →
	email → recovery → resolved email (5m group interval).
- There is a real gap between outage time and detection time (~50s scrape
	latency + 2m pending window). Detection latency is the alerting system's
	budget, not a bug.
- Behavioural finding: under (mild) pressure, the responder did not consult
	the runbook. A runbook audit afterwards confirmed the runbook is accurate
	and complete — so the fix is habit, not documentation: open the runbook
	first, always, even when you think you know the answer.

## Action items

- [x] Runbook audit after the drill — docs/runbooks/app-down.md verified accurate
- [ ] Habit: runbook opened first in every future incident, drill or real
