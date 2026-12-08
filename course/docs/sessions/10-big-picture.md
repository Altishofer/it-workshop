# Session 10: The big picture, real CVs and the teardown

**Time:** 1 hour. **Start:** nothing to prepare. **Result:** you can place a CV's tech words on the map, and the cloud setup is gone.

## Videos

- [Kubernetes Explained in 100 Seconds](https://www.youtube.com/watch?v=PziYflu8cB8) (Fireship).
- [What are Microservices?](https://www.youtube.com/watch?v=CdBtNQZH8a4) (IBM Technology).
- [OAuth 2 Explained In Simple Terms](https://www.youtube.com/watch?v=ZV5yTm4pT8g) (ByteByteGo).

## Goals

- You can explain the [map](../map.md) of everything you built, from the first web service to the cloud.
- You know four topics without hands-on: [login](../concepts/login.md), [architecture styles](../concepts/architecture-styles.md), [security](../concepts/security.md) and [Kubernetes](../concepts/kubernetes.md).
- You read real CVs and judge whether a stack fits a job ad.
- You see that infrastructure written as code can be removed as cleanly as it was built.

## Exercise

1. **The map (15 minutes).** Explain the map to your facilitator, box by box. Where does each session fit?
2. **Concept cards (10 minutes).** Go through the four concept cards. Mark the words you have seen in CVs.
3. **Real CVs (20 minutes).** Your facilitator shows 2–3 anonymized CVs **on paper or on their screen**. Real CVs never go into the repository or the Codespace. For each CV: circle every tech word, place it on the map, then compare with a job ad. What fits, what is missing, what would you ask in the interview? The [beyond the course](../glossary.md) page helps with words outside the course.
4. **Teardown (15 minutes).** Your facilitator removes the cloud setup in this order: production, test, then the shared bootstrap. Each `terraform destroy` shows a plan with `-` (destroy) for every resource. At the end, nothing is left in the AWS account and nothing costs money.

## Planned failure

Before destroying the stages, try to destroy the bootstrap first. Its teardown guard refuses: *the stages still exist*. Without the guard, the stages would lose their state and their deploy roles, and nobody could remove them cleanly any more. Then destroy in the right order.

## CV words

Kubernetes, Helm, microservices, monolith, message queue, Kafka, SSO, OAuth, OWASP, penetration test, Jira, Scrum, Kanban. See the [CV words card for session 10](../cards/10-big-picture.md).
