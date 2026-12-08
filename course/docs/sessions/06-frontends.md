# Session 6: Three frontends

**Time:** 1.5 hours. **Start:** `scripts/catch-up.sh 05`, then `cp -r checkpoints/session-06/frontend-* work/`. **Result:** the same todo screen three times.

## Videos

- [JavaScript in 100 Seconds](https://www.youtube.com/watch?v=DHjqpvDnNGE), [React in 100 Seconds](https://www.youtube.com/watch?v=Tn6-PIqc4UM), [Angular in 100 Seconds](https://www.youtube.com/watch?v=Ata9cSC2WpM), [TypeScript in 100 Seconds](https://www.youtube.com/watch?v=zQnBQ4tB3ZA) (Fireship, about 2 minutes each).

## Goals

- You see the **frontend**: the part that runs in the browser, made of HTML (structure), CSS (look) and **JavaScript** (behavior).
- You compare plain JavaScript with two **frameworks**, React and Angular, on the same screen.
- You see that the frontend only talks to the API. A developer who does both is **full-stack**.

## Exercise

Keep the API running in one terminal (`uvicorn app.main:app --reload` in `work/`). Open a second terminal for each frontend.

1. **Plain JavaScript** (`work/frontend-plain`): `npm install`, then `npm run dev`. Open port 5500. Read `app.js`: every change to the page is written by hand.
2. **React** (`work/frontend-react`): `npm install`, then `npm run dev`. Open port 5173. Read `src/App.jsx`: you describe the page for the current data, React updates it.
3. **Angular** (`work/frontend-angular`): `npm install`, then `npm start`. Open port 4200. Read `src/app/app.ts` and `todo.service.ts`: **TypeScript** (JavaScript with types), a template and a service, more structure.
4. Add a todo in one frontend and reload another: all three show the same data, because they share one API.

Each frontend sends its `/api` requests to its own development server, which passes them on to the API (a **proxy**). In the cloud, CloudFront does the same job.

## Planned failure

Stop the API with Ctrl+C. The screens show *Cannot reach the API. Is it running?*. The frontend is fine; the backend is missing. Start the API again and reload.

## CV words

frontend, HTML, CSS, JavaScript, TypeScript, React, Angular, Vue, Svelte, single-page application, full-stack. See the [CV words card for session 6](../cards/06-frontends.md).
