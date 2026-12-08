# IT Workshop

Ten hands-on sessions that show how software is built, run and deployed, so you can place every tech word in a CV and judge whether a candidate's stack fits a job ad.

One small todo app grows a layer each session: from a few lines of web service on your screen to a service that runs in the cloud with a public address, a test stage and a production stage.

## How a session works

1. **Before:** watch the videos on the session page (at most 15 minutes). Write down every word you do not understand. Not understanding everything is fine; the list is what the session answers.
2. **During:** about 1 hour (session 6: 1.5 hours). You type, your facilitator sits next to you. Every session has one **planned failure** that you fix yourself.
3. **After:** read the session's **CV words card** and tick the boxes on your session issue on the progress board.

## Where you work

Everything runs in a **GitHub Codespace**: VS Code (a code editor) in your browser, with all tools already installed. Nothing gets installed on your laptop.

Your files live in the `work/` folder. If a session goes wrong, your facilitator runs `scripts/catch-up.sh` and you start the next session from a clean copy.

## The sessions

| # | Topic | What you build or see |
|---|-------|-----------------------|
| – | [Before session 1](pre-course.md) | One hour of Python basics on video |
| 1 | [REST API](sessions/01-rest-api.md) | A small web service with FastAPI, todos kept in memory |
| 2 | [Git and GitHub](sessions/02-git.md) | Save versions, undo a mistake, review a change |
| 3 | [The API grows up](sessions/03-api-grows.md) | Classes, logging, a protected route, Swagger |
| 4 | [Database](sessions/04-database.md) | The todos move into a real database |
| 5 | [Tests and CI](sessions/05-tests-ci.md) | Break a test on purpose, watch the pipeline go red |
| 6 | [Three frontends](sessions/06-frontends.md) | The same screen in plain JavaScript, React and Angular |
| 7 | [Packages and containers](sessions/07-containers.md) | Install packages, put the app in a container |
| 8 | [Cloud and first rollout](sessions/08-cloud.md) | Tour of the AWS setup, change it, ship a change |
| 9 | [Failure drills](sessions/09-failure-drills.md) | Missing permission, blocked attack, a broken copy |
| 10 | [Big picture](sessions/10-big-picture.md) | The whole map, real CVs, removing everything |

!!! warning "Real CVs stay out"
    Real CVs never go into this repository or the Codespace. We read them on paper or on the facilitator's screen.
