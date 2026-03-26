# 🆕 Новая функциональность: Управление курсами и пользователями

## ✅ Что было добавлено

### 1. Управление курсами (admin/courses.html)

**Возможности:**
- ✅ **Добавить курс** - пополнения список новыми курсами через интерактивный modal
- ✅ **Просмотр курсов** - список всех созданных курсов с деталями
- ✅ **Удалить курс** - быстро удалить ненужные курсы
- ✅ **Сохранение в localStorage** - данные сохраняются между сеансами

**Как использовать:**
1. Откройте `admin/courses.html`
2. Нажмите кнопку "+ Добавить новый курс"
3. Заполните название и описание курса
4. Нажмите "Добавить"
5. Курс появится в списке ниже

**Структура сохранения:**
```javascript
{
  id: 1234567890,
  title: "Название курса",
  description: "Описание",
  createdAt: "2026-03-26T10:30:00.000Z"
}
```

### 2. Управление администраторами (admin/users.html)

**Возможности:**
- ✅ **Добавить администратора** - создавать новые аккаунты администраторов
- ✅ **Удалить администратора** - удалять ненужных администраторов
- ✅ **Просмотр администраторов** - список всех администраторов в отдельной вкладке
- ✅ **Защита** - главный администратор (admin@example.com) не может быть удален
- ✅ **Валидация** - проверка уникальности email и длины пароля

**Как использовать:**
1. Откройте `admin/users.html`
2. Нажмите на вкладку "Администраторы"
3. Нажмите кнопку "Добавить администратора"
4. Заполните форму:
   - **Имя** - полное имя администратора
   - **Email** - уникальный email адрес
   - **Пароль** - минимум 6 символов
5. Нажмите "Добавить администратора"

**Валидация:**
- ✅ Все поля обязательны
- ✅ Email должен быть в формате xxx@example.com
- ✅ Пароль минимум 6 символов
- ✅ Email должен быть уникальным (не может быть дупликатов)

### 3. Удаление студентов (admin/users.html)

**Улучшения:**
- ✅ Кнопка "Удалить" рядом с каждым студентом
- ✅ Подтверждение перед удалением
- ✅ Долгосрочное сохранение (localStorage)

---

## 🔧 Технические детали

### Курсы - localStorage ключ:
```javascript
// Получить все курсы
const courses = JSON.parse(localStorage.getItem('courses') || '[]');

// Добавить курс
const newCourse = {
  id: Date.now(),
  title: "Мой курс",
  description: "Описание",
  createdAt: new Date().toISOString()
};
courses.push(newCourse);
localStorage.setItem('courses', JSON.stringify(courses));

// Удалить курс по индексу
courses.splice(index, 1);
localStorage.setItem('courses', JSON.stringify(courses));
```

### Администраторы - localStorage ключ:
```javascript
// Получить всех администраторов
const admins = JSON.parse(localStorage.getItem('admins') || '[]');

// Добавить администратора
const newAdmin = {
  name: "Иван Петров",
  email: "ivan@example.com",
  password: "password123"
};
admins.push(newAdmin);
localStorage.setItem('admins', JSON.stringify(admins));

// Удалить администратора по индексу
admins.splice(index, 1);
localStorage.setItem('admins', JSON.stringify(admins));
```

### Студенты - localStorage ключ:
```javascript
// Ключ: 'studentsDB'
const students = JSON.parse(localStorage.getItem('studentsDB') || '[]');

// Удалить студента
students = students.filter(s => s.email !== email);
localStorage.setItem('studentsDB', JSON.stringify(students));
```

---

## 📸 Примеры использования

### Добавить курс программно:
```javascript
// В консоли браузера (F12 → Console)
const newCourse = {
  id: Date.now(),
  title: "Веб-разработка",
  description: "Полный курс по созданию веб-приложений",
  createdAt: new Date().toISOString()
};

let courses = JSON.parse(localStorage.getItem('courses') || '[]');
courses.push(newCourse);
localStorage.setItem('courses', JSON.stringify(courses));
console.log('✅ Курс добавлен!');
```

### Вывести все курсы:
```javascript
const courses = JSON.parse(localStorage.getItem('courses') || '[]');
console.table(courses);
```

### Добавить администратора программно:
```javascript
const newAdmin = {
  name: "Сергей Иванов",
  email: "sergey@example.com",
  password: "securepass123"
};

let admins = JSON.parse(localStorage.getItem('admins') || '[]');
admins.push(newAdmin);
localStorage.setItem('admins', JSON.stringify(admins));
console.log('✅ Администратор добавлен!');
```

---

## ⚠️ Важные замечания

### Безопасность
- **ВНИМАНИЕ**: Пароли хранятся в localStorage в plain text
- Для production нужно использовать backend с bcrypt хешированием
- Никогда не передавайте пароли в открытом виде

### Данные
- Все данные хранятся в браузере (localStorage)
- При очистке кэша браузера - все данные будут потеряны
- Для постоянного хранения нужна база данных (MySQL/PostgreSQL)

### Функциональность
- Редактирование курсов пока не реализовано
- Для более сложных операций нужен backend API
- Рекомендуется использовать с Node.js/Express для production

---

## 🚀 Как интегрировать с backend

### Для Node.js/Express:

```javascript
// POST /api/courses - Добавить курс
app.post('/api/courses', (req, res) => {
  const { title, description } = req.body;
  // Сохранить в БД
  const course = {
    id: Date.now(),
    title,
    description,
    createdAt: new Date()
  };
  // db.courses.insert(course);
  res.json({ success: true, course });
});

// DELETE /api/courses/:id - Удалить курс
app.delete('/api/courses/:id', (req, res) => {
  // db.courses.delete({ id: req.params.id });
  res.json({ success: true });
});

// GET /api/admins - Получить всех администраторов
app.get('/api/admins', (req, res) => {
  // const admins = db.admins.findAll();
  res.json(admins);
});

// POST /api/admins - Добавить администратора
app.post('/api/admins', (req, res) => {
  const { name, email, password } = req.body;
  // const hashedPassword = bcrypt.hash(password, 10);
  // db.admins.insert({ name, email, password: hashedPassword });
  res.json({ success: true });
});
```

### Обновить frontend код:

```javascript
// Обновить функцию addNewAdmin
async function addNewAdmin(e) {
  e.preventDefault();
  const name = document.getElementById('adminName').value;
  const email = document.getElementById('adminEmail').value;
  const password = document.getElementById('adminPassword').value;

  try {
    const response = await fetch('/api/admins', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name, email, password })
    });

    if (response.ok) {
      alert('✅ Администратор добавлен!');
      closeAddAdminModal();
      loadAdmins();
    } else {
      alert('❌ Ошибка: ' + await response.text());
    }
  } catch (error) {
    alert('❌ Ошибка подключения: ' + error.message);
  }
}
```

---

## 📞 Нужна помощь?

- **Проверьте DevTools** (F12 → Console) на наличие ошибок
- **Очистите localStorage** если что-то сломалось: 
  ```javascript
  localStorage.clear();
  ```
- **Проверьте сохранение:**
  ```javascript
  console.log(localStorage.getItem('courses'));
  console.log(localStorage.getItem('admins'));
  console.log(localStorage.getItem('studentsDB'));
  ```

---

**Версия:** 2.0  
**Дата:** 26 марта 2026  
**Статус:** ✅ Готово к использованию
