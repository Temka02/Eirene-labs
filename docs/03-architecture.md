# Компоненты, связанные с лимитом задач

Схема показывает путь действия для [CR-1](02-validation.md#cr-1-настраиваемый-лимит-задач-в-работе). Основа — [карта функций Eirene](00-project.md#карта-пользовательских-функций) и [диаграмма отказа US-3](diagrams/limit.png) из ЛР2. Сплошные стрелки обозначают текущие связи. Пунктиром показано чтение персонального лимита, которое потребуется добавить.

## Путь запроса

```mermaid
flowchart TD
  Card["Карточка задачи"]
  TaskApi["tasksApi: updateTask"]
  Other["Вызов POST /api/tasks"]
  Controller["taskController: updateTask / createTask"]
  Tasks[("MongoDB: задачи")]
  Settings["Настройки профиля"]
  AuthApi["authApi: getMe / updateMe"]
  Auth["authController: getMe / updateMe"]
  Users[("MongoDB: пользователи")]

  Card --> TaskApi
  TaskApi -->|"PUT /api/tasks/:id"| Controller
  Other --> Controller
  Controller -->|"Подсчёт активных задач и запись статуса"| Tasks
  Controller -->|"Результат или ошибка 400"| TaskApi
  Settings --> AuthApi
  AuthApi -->|"GET и PUT /api/auth/me"| Auth
  Auth -->|"Чтение и запись профиля"| Users
  Controller -. Чтение лимита владельца .-> Users
```

| Компонент | Текущая роль и изменения по CR-1 |
|---|---|
| [Карточка задачи](../client/src/pages/tasks/TaskDetailsPage.tsx) и [tasksApi](../client/src/features/tasks/tasksApi.ts) | `handleTakeToWork` отправляет `status: "in_progress"` и показывает предупреждение с числом 5. В предупреждении нужно использовать `limit` из ответа сервера. |
| [Маршруты задач](../server/src/routes/taskRoutes.ts) и [taskController](../server/src/controllers/taskController.ts) | `createTask` и `updateTask` используют `MAX_ACTIVE_TASKS`. Нужны чтение лимита владельца, проверка фактического перехода в `in_progress` при обновлении и возврат лимита при отказе. |
| [Модель Task](../server/src/models/Task.ts) | `userId` и `status` используются для подсчёта активных задач. При снижении лимита существующие записи сохраняются со своими статусами. |
| [Настройки](../client/src/pages/settings/SettingsPage.tsx), [authApi](../client/src/features/auth/authApi.ts) и [типы профиля](../client/src/entities/user/model.ts) | Добавить выбор значения от 1 до 5 и поле `activeTaskLimit` в обмен данными профиля. |
| [authController](../server/src/controllers/authController.ts) и [модель User](../server/src/models/User.ts) | `getMe` возвращает настройки профиля, `updateMe` принимает изменения. Добавить поле, проверку целого числа от 1 до 5 и значение 5 для аккаунтов без настройки. |
