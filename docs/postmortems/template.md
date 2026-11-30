```markdown
# Postmortem: <one-line title>

**Date:** <when it happened>
**Severity:** <1 = platform down, 2 = degraded, 3 = cosmetic>
**Duration:** <X minutes, detection to recovery>
**Detected by:** <monitoring alert / pipeline / manual notice>

## What happened

<Plain-language story: what broke, what a user would have experienced.>

## Timeline (with times)

- HH:MM — <what happened>
- HH:MM — <how it was detected>
- HH:MM — <diagnosis>
- HH:MM — <fix applied>
- HH:MM — <recovery confirmed>

## Root cause

<The deepest cause you can honestly reach. Not the symptom.>

## What fixed it

<The immediate fix, and whether a structural fix is also needed.>

## What we learned

<The lesson that generalises beyond this incident.>

## Action items

- [ ] <task> — <where it lives: repo, runbook, alert config>
```
