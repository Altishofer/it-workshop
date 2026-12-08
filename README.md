# IT Workshop 👋

**Learn how software is built, run and shipped, by building a small app yourself. No IT background needed.**

[![Open the course website](https://img.shields.io/badge/📖_Course_website-open-2ea44f?style=for-the-badge)](https://altishofer.github.io/it-workshop/)
[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/Altishofer/it-workshop)

You will hear words like *Python, Git, REST API, Docker, React, AWS or CI/CD* in every CV you read. After this course you know what each of them means, because you have used each one at least once. You will be able to place every word on a map and judge whether a candidate's experience fits a job ad.

---

## What you will build

A **todo list**. It starts as a few lines of code on your screen and grows a little every session until it runs in the cloud with a real web address, just like the software real companies build.

```
 Web service  →  Git  →  Better API  →  Database  →  Tests  →  Web pages  →  Container  →  Cloud
      1          2         3             4            5           6             7          8–10
```

## How it works

| | |
|---|---|
| 🗓️ **10 sessions** | About one hour each (session 6 takes 1.5 hours). |
| 🎬 **Before each session** | Watch a few short videos (15 minutes at most) and write down every word you don't understand. That list is what the session answers. |
| ⌨️ **During the session** | You type, your facilitator sits next to you. |
| 💥 **One planned failure** | Every session breaks something on purpose, and you fix it. That's how real IT work feels. |
| 🃏 **After the session** | Read the session's *CV words card*: the words you can now recognize in a CV. |

**Not understanding everything is fine.** Nobody in IT knows everything. The goal is to know where each word belongs.

## The ten sessions

| # | Topic | What you do |
|---|---|---|
| – | Before you start | One hour of Python basics on video |
| 1 | REST API | A small web service with FastAPI, the todos kept in memory |
| 2 | Git and GitHub | Save versions, undo a mistake, review a change |
| 3 | The API grows up | Classes, logging, a protected route, Swagger |
| 4 | Database | The todos move into a real database |
| 5 | Tests and CI | Break a test on purpose, watch the pipeline go red |
| 6 | Three frontends | The same screen in plain JavaScript, React and Angular |
| 7 | Packages and containers | Put the app in a container |
| 8 | Cloud and first rollout | Look around the AWS setup, change it, ship a change |
| 9 | Failure drills | A missing permission, a blocked attack, a broken copy |
| 10 | Big picture | The whole map, real CVs, and cleaning everything up |

Each session has its own page on the **[course website](https://altishofer.github.io/it-workshop/)**, with videos, goals, the exercise and the CV words.

## Getting started

1. **Open the [course website](https://altishofer.github.io/it-workshop/)** and read *Before session 1*.
2. **Open your workspace:** click the green **Code** button on this page → **Codespaces** → **Create codespace on main**. A code editor opens in your browser with everything installed. Nothing gets installed on your laptop.
3. **Your files go in the `work/` folder.** That folder is yours to change.

### Something went wrong? 🛟

Nothing is ever lost. Each session has a clean starting point, and one command gets you there. Your old files are kept in a backup first:

```bash
scripts/catch-up.sh 03      # start as if session 3 is finished
```

## A few house rules

- 🔒 **Real CVs never go into this project.** We read them on paper or on the facilitator's screen.
- 🌍 **This project is public**, so anyone can read it. It only holds made-up demo data.
- 🙋 **Ask anything, anytime.** There are no stupid questions in this course.

---

<sub>Running the course? The setup steps and technical background are in the [facilitator guide](FACILITATOR.md).</sub>
