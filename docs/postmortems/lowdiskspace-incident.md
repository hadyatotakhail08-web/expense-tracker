 # Postmortem: LowDiskSpace — real production incident

**Date:** 29–30 November 2026  
**Severity:** 2 (degraded — approaching full root filesystem)  
**Duration:** unknown onset; alert fired 29 Nov 17:16, mitigated 30 Nov ~13:50  
**Detected by:** Monitoring (LowDiskSpace alert, Alertmanager email)

## What happened

The server's root filesystem gradually filled over weeks until the LowDiskSpace
alert fired at ~90% usage. This was a real incident, not a drill: the platform
kept serving, but a full disk would have meant the app failing to write to its
SQLite database, logs failing, and containers failing to start.

## Timeline (with times)

- Weeks prior — Root disk usage trending up: ~74% (Phase 8 monitoring setup)
	→ 87.3% (visible in Phase 9 Grafana screenshot) → 91% when first examined
- 29 Nov 17:16 — LowDiskSpace FIRING email — detected by the platform's own monitoring
- 29 Nov 17:21 — RESOLVED email (5m group interval) — usage dipped back under the threshold
- 30 Nov 13:41 — SSH login banner still showing 90.1% — the email had sat unread
	for ~20 hours while the condition persisted
- 30 Nov ~13:45 — Response: `docker system df` showed 1.579GB of images and
	435MB build cache; `docker system prune -f` reclaimed 218MB (→ 88%)
- 30 Nov ~13:50 — `docker image prune -a -f` reclaimed 4MB more; root settled at 88%

## Root cause

Two stacked causes:

1. Every deploy (`docker compose up -d --build`) leaves the previous image's
	 layers and build cache behind. Nothing ever pruned them, so disk usage
	 could only trend upward.
2. The root volume is 6.8GB — the minimum size AWS offers — and holds the OS,
	 five images, Docker volumes, and monitoring history. There was never
	 meaningful headroom, so the disk was guaranteed to fill.

## What fixed it

Immediate: `docker system prune` cleared build cache and unused images (222MB
total, landing at 88%).

Note: `docker system df` reported 1.566GB "reclaimable" images, but image prune
only freed 4MB — the reclaimable figure mostly counted layers shared with images
actively in use. The disk wasn't dirty; it was small.

## What we learned

- The alerting worked exactly as designed: detection, FIRING email, RESOLVED
	cycle all correct, with email timestamps as evidence.
- But email is a notification, not a pager: the FIRING email sat unread for
	~20 hours while the condition persisted. A monitoring channel nobody reads
	at 3am is a monitoring gap in itself.
- "Free" tier disk sizes are small enough that normal operations (weekly
	deploys) become an incident within weeks. Capacity planning is part of
	operations, not an optimisation.

## Action items

- [ ] Resize the EBS root volume 6.8GB → 16GB (one Terraform line in the infra
	repo, pennies/month) — the structural fix
- [ ] Add a LowDiskSpace warning alert at 75% — alert before crisis, not at it
			(`monitoring/alert_rules.yml`)
- [ ] Treat monitoring emails as same-day work — runbook addition to `app-down.md`'s
			escalation culture
- [ ] Scheduled `docker system prune` (cron) as the bridge fix — rebuilds always
			re-accumulate
