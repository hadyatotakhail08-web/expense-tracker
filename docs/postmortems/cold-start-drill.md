 # Postmortem: Cold-start (reboot) drill (Phase 10, Drill 4)

**Date:** 30 November 2026  
**Severity:** 2 (drill — full platform down)  
**Duration:** ~2 minutes to fully serving; ~4 minutes to SSH-able  
**Detected by:** Not applicable (deliberate reboot; no alert fired — see below)

## What happened

As a deliberate drill, the entire server was rebooted (`sudo reboot`) to measure
how long the platform takes to fully recover with no human intervention — the
disaster-recovery number: if the box died at 3am, when are users served again?

## Timeline (with times)

- 15:48:58 — `sudo reboot` — the box goes down
- 15:49:18 — GitHub Actions runner active again: 20 seconds after reboot
	(systemd starts it as a priority service)
- ~15:49–15:50 — All five containers restart themselves via Docker's
	`restart: always` policy — zero human input
- 15:52:40 — SSH accepts connections again (the boot is the slow part;
	containers were healthy well before this)
- 15:52:57 — Full verification: 5 containers Up, health ok, runner active

## Root cause

Not applicable — deliberate drill. The properties it verified: Docker restart
policies and systemd services bring the platform back unattended.

## What fixed it

Nothing needed fixing. The platform resurrected itself in about two minutes.

## What we learned

- Cold start time: **~2 minutes to fully serving, ~4 minutes to SSH-able.**
- The app was down for less than the 2-minute AppDown pending window, so no
	alert ever fired: cold starts recover faster than the detection threshold.
	Reboots don't page me — a healthy property of a self-healing platform.
- The CD pipeline survived too: the runner was back in 20 seconds, so a deploy
	could have run almost immediately after a crash.
- The reboot also applied pending kernel security updates
	(7.0.0-1014-aws → 7.0.0-1018-aws) and cleared the "System restart required"
	warning — the drill doubled as production patching.

## Action items

- [x] Verified: restart policies and systemd deliver unattended recovery
- [ ] Record cold-start time (~2 min) in README as the platform's DR figure
