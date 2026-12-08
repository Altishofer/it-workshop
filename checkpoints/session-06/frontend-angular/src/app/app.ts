// Angular: a component combines a template (the HTML) with a TypeScript class (the data).
// TypeScript is JavaScript with types: the Todo interface says what a todo looks like.
import { Component, inject, signal } from '@angular/core';
import { Observable } from 'rxjs';
import { Todo, TodoService } from './todo.service';

@Component({
  selector: 'app-root',
  template: `
    <h1>Todos (Angular)</h1>
    @if (error()) {
      <p class="error" role="alert">{{ error() }}</p>
    }
    <form (submit)="add($event, title)">
      <input #title type="text" aria-label="New todo" placeholder="What needs doing?" />
      <button type="submit">Add</button>
    </form>
    <ul>
      @for (todo of todos(); track todo.id) {
        <li [class.done]="todo.done">
          <span>{{ todo.title }}</span>
          @if (!todo.done) {
            <button (click)="run(service.markDone(todo.id))">Done</button>
          }
          <button (click)="run(service.remove(todo.id))">Delete</button>
        </li>
      }
    </ul>
  `,
})
export class App {
  protected service = inject(TodoService);
  protected todos = signal<Todo[]>([]);
  protected error = signal('');

  constructor() {
    this.refresh();
  }

  add(event: Event, input: HTMLInputElement) {
    event.preventDefault();
    const text = input.value.trim();
    if (!text) return;
    this.run(this.service.add(text));
    input.value = '';
  }

  run(action: Observable<unknown>) {
    action.subscribe({ next: () => this.refresh(), error: () => this.showError() });
  }

  refresh() {
    this.service.list().subscribe({
      next: (todos) => {
        this.todos.set(todos);
        this.error.set('');
      },
      error: () => this.showError(),
    });
  }

  private showError() {
    this.error.set('Cannot reach the API. Is it running?');
  }
}
