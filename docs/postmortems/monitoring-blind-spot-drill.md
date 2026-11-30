 # Postmortem: Monitoring-blind-spot drill (Phase 10, Drill 3)

**Date:** 30 November 2026  
**Severity:** 2 (drill — double failure: monitor + app)  
**Duration:** ~5.5 minutes of undetected total outage  
**Detected by:** Nothing. That was the point.

## What happened

As a deliberate drill, Prometheus (the monitoring stack itself) was stopped
first, then the app. With both down, the platform produced zero alerts: no
pending, no firing, no email. The app was fully down and every monitoring
channel stayed silent.

## Timeline (with times)

- 14:14:28 — Prometheus stopped (the watcher dies)
- ~14:14:40 — App stopped (double failure)
- 14:14–14:20 — Blind spot: total platform outage, zero notifications received
- 14:20:06 — Recovery begins: Prometheus started, then app started
- 14:20:10 — Health ok, targets both UP again

## Root cause

The AppDown alert is evaluated *by Prometheus*. When the evaluator itself is
the failed component, no evaluation happens, and Alertmanager (still alive)
has nothing to forward. A monitoring stack cannot alert on its own death —
the dead cannot report their own murder. This is a structural blind spot of
all self-hosted monitoring, not a misconfiguration.

## What fixed it

Restarting Prometheus then the app. But the drill's real output is the finding:
self-hosted monitoring has an unobservable failure mode.

## What we learned

- "Monitoring is down" does not look like red lights — it looks like a
	false sense of calm. No alerts is not the same as no problems.
- The only fix for a blind spot is a watcher outside the system being watched.
- Observation window was shorter than planned in this drill (the responder
	sprinted through the observe phase); the silence was still conclusively
	demonstrated. Future drills: the observe phase is the drill.

## Action items

- [ ] Build an external heartbeat: a scheduled GitHub Actions workflow
	(running on GitHub's infrastructure, not the server) that curls
	https://app.thehimma.com/health every hour and notifies on failure —
	lives in .github/workflows/ (later phase)
