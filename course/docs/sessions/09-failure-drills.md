# Session 9: Failure drills

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 07`. **Result:** you have seen three things go wrong in a controlled way, and what stopped the damage.

## Videos

- [Running an SQL Injection Attack](https://www.youtube.com/watch?v=ciNHn38EyRc) (Computerphile).

## Goals

- You see **least privilege**: each part may do only what it needs, so a missing permission stops a deploy instead of breaking production.
- You see a **WAF** (web application firewall) block an attack before it reaches the app.
- You see **high availability**: the site keeps working when one copy of the API fails.

## Exercise

**Drill 1: missing permission.** Your facilitator sets `drill_missing_permission = true` in `infra/envs/test/main.tf` and applies it: the test deploy role loses the right to upload images. Make any small change in `work/`, open a pull request, merge. The deploy turns red at *Build the API image and push it*, with `not authorized to perform: ecr:PutImage`. Nothing was shipped, not to test and not to production. Your facilitator sets it back to `false`, applies, and re-runs the failed job: green.

**Drill 2: the firewall blocks an attack.** Open the test address and add `/api/todos?q=CV`: a normal search, answer 200. Now add `/api/todos?q=' OR 1=1--`, a typical **SQL injection** (trying to sneak SQL into a search). The answer is **403 Forbidden**: the WAF stopped it in front of the app. Your facilitator shows the blocked request in the WAF logs. The app would have been safe anyway, because the ORM never glues input into SQL. Two layers are better than one.

**Drill 3: a copy fails.** Your facilitator stops one of the running API copies in the ECS console. Keep reloading the site: it keeps working, because the load balancer sends you only to healthy copies. After a minute ECS has started a replacement by itself.

## Planned failure

All three drills are planned failures. For each one, say in one sentence what went wrong and what stopped the damage.

## CV words

IAM, least privilege, role, permission, WAF, SQL injection, OWASP, high availability, health check, monitoring, logging, incident, on-call, SRE. See the [CV words card for session 9](../cards/09-failure-drills.md).
