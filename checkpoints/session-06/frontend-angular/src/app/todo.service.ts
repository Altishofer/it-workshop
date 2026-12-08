// Angular keeps the API calls in a separate class (a service) that any screen can use.
import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';

export interface Todo {
  id: number;
  title: string;
  done: boolean;
}

@Injectable({ providedIn: 'root' })
export class TodoService {
  private http = inject(HttpClient);

  list() {
    return this.http.get<Todo[]>('/api/todos');
  }

  add(title: string) {
    return this.http.post<Todo>('/api/todos', { title });
  }

  markDone(id: number) {
    return this.http.patch<Todo>(`/api/todos/${id}`, { done: true });
  }

  remove(id: number) {
    return this.http.delete<void>(`/api/todos/${id}`);
  }
}
