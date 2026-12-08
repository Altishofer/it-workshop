// Plain JavaScript: we find elements on the page and change them by hand.
const list = document.querySelector("#list");
const form = document.querySelector("#add-form");
const input = document.querySelector("#title");
const error = document.querySelector("#error");

async function api(method, path, body) {
  const response = await fetch(path, {
    method,
    headers: body ? { "Content-Type": "application/json" } : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!response.ok) throw new Error(`The API answered ${response.status}`);
  return response.status === 204 ? null : response.json();
}

function showError(message) {
  error.textContent = message;
  error.hidden = !message;
}

async function refresh() {
  try {
    const todos = await api("GET", "/api/todos");
    list.replaceChildren(...todos.map(renderTodo));
    showError("");
  } catch {
    showError("Cannot reach the API. Is it running?");
  }
}

function renderTodo(todo) {
  const item = document.createElement("li");
  item.className = todo.done ? "done" : "";
  const title = document.createElement("span");
  title.textContent = todo.title;
  item.append(title);
  if (!todo.done) {
    item.append(button("Done", () => api("PATCH", `/api/todos/${todo.id}`, { done: true })));
  }
  item.append(button("Delete", () => api("DELETE", `/api/todos/${todo.id}`)));
  return item;
}

function button(label, action) {
  const element = document.createElement("button");
  element.textContent = label;
  element.addEventListener("click", async () => {
    try {
      await action();
      await refresh();
    } catch {
      showError("Cannot reach the API. Is it running?");
    }
  });
  return element;
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const title = input.value.trim();
  if (!title) return;
  try {
    await api("POST", "/api/todos", { title });
    input.value = "";
    await refresh();
  } catch {
    showError("Cannot reach the API. Is it running?");
  }
});

refresh();
