-- ============================================================================
-- Day 30: ER Modelling -> Relational Schema & Queries in MySQL
-- ============================================================================

CREATE DATABASE IF NOT EXISTS er_modelling_demo;
USE er_modelling_demo;

-- ----------------------------------------------------------------------------
-- 1. Strong Entity: departments
-- ----------------------------------------------------------------------------
CREATE TABLE departments (
    dept_id   INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);

-- ----------------------------------------------------------------------------
-- 2. 1:N Relationship (departments -> instructors)
--    + Unary / Self-Referencing Relationship (instructors -> mentor_id)
-- ----------------------------------------------------------------------------
CREATE TABLE instructors (
    instructor_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    dept_id       INT NOT NULL,
    mentor_id     INT NULL,
    CONSTRAINT fk_instructor_dept
        FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_instructor_mentor
        FOREIGN KEY (mentor_id) REFERENCES instructors(instructor_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- ----------------------------------------------------------------------------
-- 3. Strong Entity: students
-- ----------------------------------------------------------------------------
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE
);

-- ----------------------------------------------------------------------------
-- 4. 1:1 Relationship (students <-> student_profiles)
--    Enforced via UNIQUE constraint on the foreign key student_id
-- ----------------------------------------------------------------------------
CREATE TABLE student_profiles (
    profile_id    INT AUTO_INCREMENT PRIMARY KEY,
    student_id    INT NOT NULL UNIQUE,
    date_of_birth DATE,
    address       VARCHAR(255),
    CONSTRAINT fk_profile_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ----------------------------------------------------------------------------
-- 5. Strong Entity: courses
-- ----------------------------------------------------------------------------
CREATE TABLE courses (
    course_id   INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    title       VARCHAR(120) NOT NULL
);

-- ----------------------------------------------------------------------------
-- 6. Weak Entity: course_sections (depends on courses)
--    Composite Primary Key: (course_id, section_no)
-- ----------------------------------------------------------------------------
CREATE TABLE course_sections (
    course_id  INT NOT NULL,
    section_no VARCHAR(10) NOT NULL,
    semester   VARCHAR(20) NOT NULL,
    PRIMARY KEY (course_id, section_no),
    CONSTRAINT fk_section_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ----------------------------------------------------------------------------
-- 7. M:N Relationship (students <-> courses) via Junction Table: enrollments
-- ----------------------------------------------------------------------------
CREATE TABLE enrollments (
    student_id  INT NOT NULL,
    course_id   INT NOT NULL,
    enrolled_at DATE NOT NULL DEFAULT (CURRENT_DATE),
    grade       CHAR(2) NULL,
    PRIMARY KEY (student_id, course_id),
    CONSTRAINT fk_enroll_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_enroll_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ============================================================================
-- Sample Data
-- ============================================================================

INSERT INTO departments (dept_name) VALUES
    ('Computer Science'),
    ('Mathematics');

INSERT INTO instructors (name, dept_id, mentor_id) VALUES
    ('Dr. Alice Smith', 1, NULL),
    ('Prof. Bob Johnson', 1, 1),
    ('Dr. Carol White', 2, NULL);

INSERT INTO students (first_name, last_name, email) VALUES
    ('Sameer', 'Khan', 'sameer@example.com'),
    ('Aisha', 'Patel', 'aisha@example.com');

INSERT INTO student_profiles (student_id, date_of_birth, address) VALUES
    (1, '2003-05-14', '123 Tech Lane'),
    (2, '2004-08-22', '456 Data Ave');

INSERT INTO courses (course_code, title) VALUES
    ('CS101', 'Database Management Systems'),
    ('MA201', 'Discrete Mathematics');

INSERT INTO course_sections (course_id, section_no, semester) VALUES
    (1, 'SEC-A', 'Fall 2026'),
    (1, 'SEC-B', 'Fall 2026'),
    (2, 'SEC-A', 'Fall 2026');

INSERT INTO enrollments (student_id, course_id, enrolled_at, grade) VALUES
    (1, 1, '2026-09-01', 'A'),
    (1, 2, '2026-09-01', 'A-'),
    (2, 1, '2026-09-02', 'B+');

-- ============================================================================
-- Verification & Relationship Queries
-- ============================================================================

-- 1. 1:1 Query: Fetch students with their profile details
SELECT s.student_id, s.first_name, s.last_name, p.date_of_birth, p.address
FROM students s
JOIN student_profiles p ON s.student_id = p.student_id;

-- 2. 1:N Query: List instructors and their departments
SELECT i.name AS instructor, d.dept_name AS department
FROM instructors i
JOIN departments d ON i.dept_id = d.dept_id;

-- 3. Unary (Self-Join) Query: List instructors and their mentors
SELECT i.name AS instructor, m.name AS mentor
FROM instructors i
LEFT JOIN instructors m ON i.mentor_id = m.instructor_id;

-- 4. M:N Query: List students enrolled in each course with grades
SELECT s.first_name, s.last_name, c.course_code, c.title, e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c  ON e.course_id = c.course_id;

-- 5. Weak Entity Query: List all sections for each course
SELECT c.course_code, c.title, cs.section_no, cs.semester
FROM courses c
JOIN course_sections cs ON c.course_id = cs.course_id;
