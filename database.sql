-- Создание базы данных для системы обучения (LMS)

-- Таблица Пользователи
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role ENUM('admin', 'teacher', 'student') NOT NULL,
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',
    avatar_url VARCHAR(255),
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role)
);

-- Таблица Курсы
CREATE TABLE courses (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    teacher_id INTEGER NOT NULL,
    start_date DATE,
    end_date DATE,
    status ENUM('draft', 'active', 'completed', 'archived') DEFAULT 'draft',
    max_students INTEGER,
    cover_image VARCHAR(255),
    credits INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_id) REFERENCES users(id),
    INDEX idx_teacher (teacher_id),
    INDEX idx_status (status)
);

-- Таблица Группы студентов
CREATE TABLE groups (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    course_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    max_members INTEGER DEFAULT 30,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    UNIQUE KEY unique_group (course_id, name)
);

-- Таблица Регистрация студентов в курсы
CREATE TABLE course_enrollments (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    group_id INTEGER,
    enrollment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completion_date DATE,
    status ENUM('enrolled', 'in_progress', 'completed', 'dropped') DEFAULT 'enrolled',
    final_grade DECIMAL(5, 2),
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (group_id) REFERENCES groups(id),
    UNIQUE KEY unique_enrollment (student_id, course_id),
    INDEX idx_course (course_id),
    INDEX idx_status (status)
);

-- Таблица Темы/Модули
CREATE TABLE themes (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    course_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    order_number INTEGER,
    status ENUM('draft', 'published') DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_course (course_id)
);

-- Таблица Задания
CREATE TABLE assignments (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    theme_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type ENUM('test', 'document', 'practical', 'project') NOT NULL,
    max_score INTEGER DEFAULT 100,
    deadline DATE,
    allow_late_submission BOOLEAN DEFAULT FALSE,
    late_submission_penalty INTEGER DEFAULT 0,
    status ENUM('draft', 'published', 'closed') DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (theme_id) REFERENCES themes(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    INDEX idx_theme (theme_id),
    INDEX idx_deadline (deadline)
);

-- Таблица Тесты
CREATE TABLE tests (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    assignment_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    time_limit INTEGER COMMENT 'время в минутах',
    shuffle_questions BOOLEAN DEFAULT FALSE,
    show_correct_answers BOOLEAN DEFAULT TRUE,
    attempts_allowed INTEGER DEFAULT 1,
    passing_score INTEGER DEFAULT 70,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assignment_id) REFERENCES assignments(id) ON DELETE CASCADE,
    INDEX idx_assignment (assignment_id)
);

-- Таблица Вопросы
CREATE TABLE questions (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    test_id INTEGER NOT NULL,
    question_type ENUM('single_choice', 'multiple_choice', 'short_answer', 'essay') NOT NULL,
    text TEXT NOT NULL,
    image_url VARCHAR(255),
    explanation TEXT,
    points INTEGER DEFAULT 1,
    order_number INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE,
    INDEX idx_test (test_id)
);

-- Таблица Варианты ответов
CREATE TABLE answer_options (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    question_id INTEGER NOT NULL,
    text TEXT NOT NULL,
    image_url VARCHAR(255),
    is_correct BOOLEAN DEFAULT FALSE,
    order_number INTEGER,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    INDEX idx_question (question_id)
);

-- Таблица Попытки прохождения тестов
CREATE TABLE test_attempts (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    student_id INTEGER NOT NULL,
    test_id INTEGER NOT NULL,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME,
    score INTEGER,
    status ENUM('in_progress', 'completed', 'abandoned') DEFAULT 'in_progress',
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE,
    INDEX idx_student (student_id),
    INDEX idx_test (test_id)
);

-- Таблица Ответы студентов на вопросы
CREATE TABLE student_answers (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    test_attempt_id INTEGER NOT NULL,
    question_id INTEGER NOT NULL,
    answer_option_id INTEGER,
    text_answer TEXT,
    is_correct BOOLEAN,
    points_earned INTEGER,
    FOREIGN KEY (test_attempt_id) REFERENCES test_attempts(id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    FOREIGN KEY (answer_option_id) REFERENCES answer_options(id),
    INDEX idx_attempt (test_attempt_id)
);

-- Таблица Отправки заданий студентами
CREATE TABLE assignment_submissions (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    student_id INTEGER NOT NULL,
    assignment_id INTEGER NOT NULL,
    submission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    file_url VARCHAR(255),
    text_content TEXT,
    status ENUM('submitted', 'graded', 'returned') DEFAULT 'submitted',
    score INTEGER,
    feedback TEXT,
    graded_by INTEGER,
    graded_date DATETIME,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (assignment_id) REFERENCES assignments(id) ON DELETE CASCADE,
    FOREIGN KEY (graded_by) REFERENCES users(id),
    INDEX idx_student (student_id),
    INDEX idx_assignment (assignment_id),
    INDEX idx_status (status)
);

-- Таблица Оценки
CREATE TABLE grades (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    assignment_id INTEGER,
    test_id INTEGER,
    grade_value DECIMAL(5, 2),
    weight INTEGER DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (assignment_id) REFERENCES assignments(id),
    FOREIGN KEY (test_id) REFERENCES tests(id),
    INDEX idx_student (student_id),
    INDEX idx_course (course_id)
);

-- Таблица Объявления
CREATE TABLE announcements (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    course_id INTEGER NOT NULL,
    author_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES users(id),
    INDEX idx_course (course_id)
);

-- Таблица Материалы курса
CREATE TABLE course_materials (
    id INTEGER PRIMARY KEY AUTO_INCREMENT,
    theme_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    file_url VARCHAR(255),
    file_type ENUM('pdf', 'doc', 'image', 'video', 'link', 'other'),
    order_number INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (theme_id) REFERENCES themes(id) ON DELETE CASCADE,
    INDEX idx_theme (theme_id)
);