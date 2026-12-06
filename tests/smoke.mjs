import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';

const base = 'http://localhost:5000/api';
async function call(path, expectedStatus, options = {}) {
  const response = await fetch(base + path, { ...options, signal: AbortSignal.timeout(10000) });
  assert.equal(response.status, expectedStatus, path);
  return response.json();
}

const account = await call('/auth/register', 201, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    name: 'Проверка', surname: 'Запуска',
    email: `lab-${randomUUID()}@example.org`, password: randomUUID(),
  }),
});
const headers = { Authorization: `Bearer ${account.accessToken}`, 'Content-Type': 'application/json' };
const title = 'Подготовить паспорт проекта';
const task = await call('/tasks', 201, { method: 'POST', headers, body: JSON.stringify({ title }) });
assert.equal(task.title, title);
assert.equal(task.status, 'todo');
const list = await call('/tasks', 200, { headers });
assert.ok(list.data.some(item => item._id === task._id && item.title === title));
console.log('OK: регистрация 201, создание задачи 201, задача найдена в списке 200.');
