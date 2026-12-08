// React: we describe what the page should look like for the current data (state),
// and React updates the page whenever the state changes.
import { useEffect, useState } from "react";

const PAGE_TITLE = "Todos (React)";

async function api(method, path, body) {
  const response = await fetch(path, {
    method,
    headers: body ? { "Content-Type": "application/json" } : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!response.ok) throw new Error(`The API answered ${response.status}`);
  return response.status === 204 ? null : response.json();
}

export default function App() {
  const [todos, setTodos] = useState([]);
  const [title, setTitle] = useState("");
  const [error, setError] = useState("");

  async function run(action) {
    try {
      await action();
      setTodos(await api("GET", "/api/todos"));
      setError("");
    } catch {
      setError("Cannot reach the API. Is it running?");
    }
  }

  useEffect(() => {
    run(async () => {});
  }, []);

  async function add(event) {
    event.preventDefault();
    const text = title.trim();
    if (!text) return;
    await run(() => api("POST", "/api/todos", { title: text }));
    setTitle("");
  }

  return (
    <main>
      <h1>{PAGE_TITLE}</h1>
      {error && <p className="error" role="alert">{error}</p>}
      <form onSubmit={add}>
        <input
          type="text"
          aria-label="New todo"
          placeholder="What needs doing?"
          value={title}
          onChange={(event) => setTitle(event.target.value)}
        />
        <button type="submit">Add</button>
      </form>
      <ul>
        {todos.map((todo) => (
          <li key={todo.id} className={todo.done ? "done" : ""}>
            <span>{todo.title}</span>
            {!todo.done && (
              <button onClick={() => run(() => api("PATCH", `/api/todos/${todo.id}`, { done: true }))}>
                Done
              </button>
            )}
            <button onClick={() => run(() => api("DELETE", `/api/todos/${todo.id}`))}>Delete</button>
          </li>
        ))}
      </ul>
    </main>
  );
}
