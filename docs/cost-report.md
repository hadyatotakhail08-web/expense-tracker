# Cost Report — Expense Tracker Platform

*Compiled 29 November 2026, from AWS Cost Explorer (CLI) and the AWS Billing console.*

## Headline

**Actual bills: $0.00.** October 2026 (issued) and November 2026 (estimated) both total
USD 0.00 across all nine active services. The platform runs inside the AWS free plan,
whose credits cover all costs during the plan period.

**Gross usage value: ~$4.30 (Oct) → ~$22.60 (Nov).** This is what the platform would
cost without credits — the number my credits are quietly absorbing. It is the number
that matters for planning, because credits are a runway, not a magic wand.

## Where the usage value comes from

Per Cost Explorer (November, by service, net of credits): every service shows $0.00
or micro-amounts. The usage is concentrated in EU (London) — the EC2 instance, EBS
volumes and Secrets Manager doing the real work. The largest single month-over-month
jump (Oct → Nov, +421.9%) tracks the monitoring stack and the continuous deploys
landing on the server all month.

## The runway calculation

| Item | Value |
| --- | --- |
| Credits remaining | US$110.56 |
| Free plan ends | 19 April 2027 (142 days) |
| Current gross usage | ~US$22.60 / month |
| Projected spend to plan end | ~US$113 (5 months) |
| Verdict | credits and plan period expire at almost exactly the same time — after April, this platform costs ~US$23/month of real money |

Decision needed before April: keep paying ~$23/month, shrink the footprint
(smaller instance, drop the dev environment), or wind the platform down and move
to the next project. Cost avoidance has a deadline; that's the difference between
"free" and "free for now".

## Budget alerting — works, but was watching the wrong number

The $10/month AWS budget email fires at 80% — and the console this month showed
344% of it. The budget was set against gross usage value, which the free plan
absorbs, so the alerts are noisy rather than wrong. Lesson: budgets must measure
the number you actually owe (post-credit), or they cry wolf every month.

## The forgotten dev instance

In October a dev instance ran unnoticed for weeks. Its cost was absorbed by the
free plan — the worst kind of invisible waste: free today, a real bill the day
the plan ends. Fix: a monthly console check now lives in the operations runbook
alongside the automated budget alerts. Automation catches the bill; a human still
catches the inventory.

## Monitoring the spend — and the spend monitor

The disk-space alert fired for real this month (server at 91% full): FIRING and
RESOLVED emails both delivered. A full disk on a paid account is a money problem —
incident cost is part of total cost, and the monitoring stack is what keeps it at
$0 of downtime. Also: reading this data required granting my IAM user a deliberate,
read-only Cost Explorer policy (`ce:GetCostAndUsage` only) — least-privilege
initially denied me my own billing data, which is the design working, not failing.

## Method

- Service breakdown: `aws ce get-cost-and-usage` (Cost Explorer API, read-only IAM policy)
- Totals: AWS Billing console, Bills for 2026-10 and 2026-11
- Costs are in USD, region EU (London) unless noted
