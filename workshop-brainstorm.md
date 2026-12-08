# IT Workshop for Tatjana: Brainstorm Summary

Date: 2026-12-08

## Goal

Tatjana works in HR and screens CVs. After the workshop she can:

- place every tech term in a CV,
- judge whether a candidate's stack fits the job ad,
- talk with engineers and hiring managers,
- and understand how software gets built.

## Format

- 8 hands-on sessions of about 1 hour each, with a facilitator next to her and Tatjana typing herself.
- One todo app that grows a layer each session.
- **Flipped classroom:** before each session she watches 10–15 minutes of YouTube video and writes down every word she didn't understand. The session starts with that list, and the hands-on part answers it.

## Before session 1: Python basics (about 1 hour)

- She watches a beginner Python video course of about 1 hour before the workshop starts, typing along in a Codespace or a browser Python playground rather than only watching.
- Goal: variables, lists, loops, if/else and functions are no longer new when session 1 starts.
- Effect: session 1 goes straight to building the todo script instead of explaining what a variable is, which buys time for session 6.
- Choose the course during planning. It must be for complete beginners, about 1 hour, with no installation required or one that matches the Codespace setup.

## Pre-session videos

- At most 15 minutes per session. She is busy, and a short video actually gets watched.
- The video is a first look, not the explanation. Not understanding all of it is fine, because that is what her word list is for.
- Pick videos for beginners that explain with pictures or analogies, not a coding tutorial.
- Choose the videos and check every link while planning. Nothing goes on the list unwatched.
- Candidate: the "… in 100 Seconds" series by Fireship covers almost every topic (Python, Git, REST APIs, SQL, Docker, React, Angular, Terraform, Kubernetes). It is very fast and dense, so it may be better as a recap after the session than as preparation. To be checked during planning.

## Sessions

| # | Topic | What she builds or sees | CV words |
|---|-------|-------------------------|----------|
| 1 | Script | Python todo list in the terminal, saved to a file | Python, Java, C#, IDE, VS Code |
| 2 | Git & GitHub | Save versions, undo a mistake, push to GitHub | Git, GitLab, branch, pull request, code review |
| 3 | REST API | The todo list becomes a small service she calls from the browser | REST, API, JSON, backend, FastAPI/Django/Spring/Node |
| 4 | Database + mapper | The todos go into a real database | SQL, PostgreSQL, MongoDB, ORM, Hibernate |
| 5 | Tests + CI/CD | Break a test on purpose, watch the pipeline go red, fix it, green | unit test, TDD, CI/CD, GitHub Actions, Jenkins |
| 6 | Frontend | The same todo screen in plain JavaScript, then React, then Angular, compared side by side | frontend, JavaScript/TypeScript, React, Angular, Vue, full-stack |
| 7 | Packages + containers | Install with pip and npm, then put the app in a Docker container | pip, npm, Maven, Docker, image |
| 8 | Cloud + big picture | Terraform deploys into the playground account. Kubernetes is explained as a picture only. One-page map, then 2–3 real anonymized CVs read together | AWS/Azure/GCP, Terraform, IaC (infrastructure as code), Kubernetes, DevOps, SRE |

## Environment

- **GitHub Codespaces:** VS Code running in the browser, so nothing gets installed on her laptop. The facilitator prepares the repository once with Python, Node, Git and Docker already set up. The running app opens through a browser link.
- **Cloud playground account** for Terraform, with a budget alert. Everything is removed with `terraform destroy` at the end of session 8.

## Real, professional deployment

"Professional" means the delivery chain is real, not that the setup is large:

- **Public HTTPS address:** the todo app runs at a real address she can open on her phone and show to colleagues.
- **Continuous deployment:** every change merged on GitHub is tested, packed into a container and deployed automatically. When the pipeline is red, nothing goes live.
- **Two stages:** a test stage and a production stage, so she sees why companies try a change somewhere safe first.
- **Infrastructure as code:** the cloud setup is written in Terraform and kept in the same repository as the app.
- **Real database:** a managed database service in the cloud replaces the local file database.
- **Basic monitoring:** logs and a simple health check, so she can see that the app is alive and what it is doing.

The facilitator builds the cloud setup before the course. In session 8 she reads the Terraform, changes one small thing (for example the app's name or size) and watches the pipeline roll it out. Writing Terraform from scratch does not fit into one hour for a beginner.

Kubernetes stays a picture only. A real Kubernetes cluster adds cost and complexity without changing what she needs to understand.

The specific cloud services are chosen during planning.

**After the course:** the last step of session 8 is `terraform destroy`, done together. It removes both stages and the database, and it shows her that infrastructure written as code can be removed as cleanly as it was created. No running cost remains.

## Course website and progress tracking

The course runs on the same tools it teaches:

- **Course website:** the session pages (videos, goals, CV words cards, exercises) are published as a small website from the course repository, using GitHub Pages. The same pipeline that deploys her todo app also publishes the course whenever its content changes.
- **Progress board:** each session is a GitHub issue with a checklist (watch the videos, word list done, exercise done, CV words card reviewed). The issues sit on a board with the columns To do, In progress and Done.
- **Who tracks what:** she ticks the boxes and moves the cards herself. The facilitator sees the same board and knows before each session whether the videos have been watched.
- **Teaching tie-in:** this is how engineering teams work, so it adds CV words for free: Jira, Kanban, Scrum, ticket, backlog, agile.
- **Public repository:** free GitHub Pages needs a public repository. The course content is not sensitive. No CVs, passwords or cloud credentials ever go into it.

## What makes it a good course

- **CV words card for every session:** the terms she just used, plus the other names for the same thing she'll see in CVs.
- **A saved state for every session:** if a session goes wrong, she starts the next one from a clean copy.
- **One planned failure per session**, which she fixes herself.
- **Facilitator notes:** what to say, what to skip, and the one sentence she should take away from each session.
- **A one-page map** of the whole system for her desk.

## Assumptions to check

- She can open github.com on her work laptop. Test this before session 1.
- A playground account is available.
- Real CVs never go into the Codespace. Read them on paper or on the facilitator's screen.

## Open question

- Session 6 may be too much for one hour with three frameworks. It may need 1.5 hours or a split into two sessions.
- Session 8 now holds the Terraform change, the pipeline rollout, the Kubernetes picture, the one-page map, reading real CVs and `terraform destroy`. That does not fit into one hour. Likely split: session 8 for cloud and deployment, session 9 for the big picture, the CVs and the teardown.
