-- =============================================================================
-- UNIVERSITY INFORMATION SYSTEM - NORMALIZED RELATIONAL DATABASE (3NF)
-- =============================================================================

-- =============================================================================
-- STEP 1: SCHEMA DESIGN (3NF - Third Normal Form)
-- =============================================================================
-- 
-- STUDENTS Table:
--   - student_id: Primary key, auto-increment
--   - name: Full name of the student
--   - email: Unique email address (UNIQUE constraint)
--   - age: Student age (CHECK constraint: age > 17)
--   - enrollment_date: When the student enrolled
-- 
-- INSTRUCTORS Table:
--   - instructor_id: Primary key, auto-increment
--   - name: Full name of the instructor
--   - department: Department assignment (Foreign key reference)
--   - email: Unique email address
--
-- DEPARTMENTS Table:
--   - department_id: Primary key, auto-increment
--   - department_name: Name of the department (UNIQUE)
--
-- COURSES Table:
--   - course_id: Primary key, auto-increment
--   - title: Course title (UNIQUE)
--   - credits: Number of credit hours (CHECK: credits >= 1 AND credits <= 4)
--   - instructor_id: Foreign key to INSTRUCTORS table
--   - department_id: Foreign key to DEPARTMENTS table
--
-- ENROLLMENTS Table:
--   - enrollment_id: Primary key, auto-increment
--   - student_id: Foreign key to STUDENTS table (ON DELETE CASCADE)
--   - course_id: Foreign key to COURSES table (ON DELETE CASCADE)
--   - grade: Student grade in the course (CHECK: grade IN ('A', 'B', 'C', 'D', 'F', 'I'))
--   - enrollment_date: Date of enrollment
--   - Composite unique constraint on (student_id, course_id) to prevent duplicate enrollments
--
-- =============================================================================
-- STEP 2: SQL TABLE CREATION
-- =============================================================================

-- Create DEPARTMENTS table
CREATE TABLE DEPARTMENTS (
    department_id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_name TEXT NOT NULL UNIQUE,
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Create STUDENTS table
CREATE TABLE STUDENTS (
    student_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    age INTEGER NOT NULL CHECK(age > 17),
    enrollment_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Create INSTRUCTORS table
CREATE TABLE INSTRUCTORS (
    instructor_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    department_id INTEGER NOT NULL,
    email TEXT NOT NULL UNIQUE,
    hire_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES DEPARTMENTS(department_id) ON DELETE RESTRICT
);

-- Create COURSES table
CREATE TABLE COURSES (
    course_id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL UNIQUE,
    credits INTEGER NOT NULL CHECK(credits >= 1 AND credits <= 4),
    instructor_id INTEGER NOT NULL,
    department_id INTEGER NOT NULL,
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (instructor_id) REFERENCES INSTRUCTORS(instructor_id) ON DELETE RESTRICT,
    FOREIGN KEY (department_id) REFERENCES DEPARTMENTS(department_id) ON DELETE RESTRICT
);

-- Create ENROLLMENTS table
CREATE TABLE ENROLLMENTS (
    enrollment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    grade TEXT CHECK(grade IN ('A', 'B', 'C', 'D', 'F', 'I')),
    enrollment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES STUDENTS(student_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES COURSES(course_id) ON DELETE CASCADE
);

-- =============================================================================
-- STEP 3: INSERT SAMPLE DATA
-- =============================================================================

-- Insert Departments (supporting data)
INSERT INTO DEPARTMENTS (department_name) VALUES
('Computer Science'),
('Mathematics'),
('Engineering');

-- Insert Students (3 students)
INSERT INTO STUDENTS (name, email, age) VALUES
('Alice Johnson', 'alice.johnson@university.edu', 20),
('Bob Smith', 'bob.smith@university.edu', 21),
('Charlie Davis', 'charlie.davis@university.edu', 19);

-- Insert Instructors (3 instructors)
INSERT INTO INSTRUCTORS (name, department_id, email) VALUES
('Dr. Sarah Wilson', 1, 'sarah.wilson@university.edu'),
('Dr. Michael Brown', 2, 'michael.brown@university.edu'),
('Dr. Emily Chen', 3, 'emily.chen@university.edu');

-- Insert Courses (3 courses)
INSERT INTO COURSES (title, credits, instructor_id, department_id) VALUES
('Database Systems', 3, 1, 1),
('Calculus II', 4, 2, 2),
('Advanced Mechanics', 3, 3, 3);

-- Insert Enrollments (4 enrollment records)
-- Covering different students and courses
INSERT INTO ENROLLMENTS (student_id, course_id, grade) VALUES
(1, 1, 'A'),  -- Alice enrolled in Database Systems with grade A
(1, 2, 'B'),  -- Alice enrolled in Calculus II with grade B
(2, 1, 'B'),  -- Bob enrolled in Database Systems with grade B
(3, 3, 'A');  -- Charlie enrolled in Advanced Mechanics with grade A

-- =============================================================================
-- STEP 4: QUERY EXECUTION
-- =============================================================================

-- Query 1: Retrieve all students enrolled in the course "Database Systems"
-- Expected: Alice Johnson and Bob Smith
SELECT DISTINCT 
    s.student_id,
    s.name,
    s.email,
    c.title,
    e.grade
FROM STUDENTS s
INNER JOIN ENROLLMENTS e ON s.student_id = e.student_id
INNER JOIN COURSES c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems'
ORDER BY s.name;

-- Query 2: List all courses along with the names of their instructors
-- Expected: All 3 courses with their instructor names
SELECT 
    c.course_id,
    c.title,
    c.credits,
    i.name AS instructor_name,
    d.department_name
FROM COURSES c
INNER JOIN INSTRUCTORS i ON c.instructor_id = i.instructor_id
INNER JOIN DEPARTMENTS d ON c.department_id = d.department_id
ORDER BY c.title;

-- Query 3: Find students who are not enrolled in any course
-- Expected: Empty (all students are enrolled), or returns students with no enrollments
SELECT 
    s.student_id,
    s.name,
    s.email,
    s.age
FROM STUDENTS s
LEFT JOIN ENROLLMENTS e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.name;

-- Query 4: Update the email address of a student
-- Example: Update Alice Johnson's email
UPDATE STUDENTS
SET email = 'alice.johnson.updated@university.edu'
WHERE student_id = 1;

-- Verify the update
SELECT student_id, name, email FROM STUDENTS WHERE student_id = 1;

-- Query 5: Delete a course by its ID
-- Example: Delete the course with ID 3 (Advanced Mechanics)
-- Note: This will also delete associated enrollments due to CASCADE constraint
DELETE FROM COURSES
WHERE course_id = 3;

-- Verify the deletion by listing remaining courses
SELECT 
    course_id,
    title,
    credits,
    (SELECT name FROM INSTRUCTORS WHERE instructor_id = COURSES.instructor_id) AS instructor_name
FROM COURSES
ORDER BY title;

-- =============================================================================
-- OPTIONAL: ADDITIONAL USEFUL QUERIES
-- =============================================================================

-- Get all enrollment records with full details
SELECT 
    e.enrollment_id,
    s.name AS student_name,
    c.title AS course_title,
    i.name AS instructor_name,
    e.grade,
    e.enrollment_date
FROM ENROLLMENTS e
INNER JOIN STUDENTS s ON e.student_id = s.student_id
INNER JOIN COURSES c ON e.course_id = c.course_id
INNER JOIN INSTRUCTORS i ON c.instructor_id = i.instructor_id
ORDER BY s.name, c.title;

-- Get student enrollment summary (count of courses per student)
SELECT 
    s.name,
    COUNT(e.enrollment_id) AS number_of_courses
FROM STUDENTS s
LEFT JOIN ENROLLMENTS e ON s.student_id = e.student_id
GROUP BY s.student_id, s.name
ORDER BY s.name;

-- Get instructor course load
SELECT 
    i.name AS instructor_name,
    COUNT(c.course_id) AS number_of_courses,
    d.department_name
FROM INSTRUCTORS i
LEFT JOIN COURSES c ON i.instructor_id = c.instructor_id
LEFT JOIN DEPARTMENTS d ON i.department_id = d.department_id
GROUP BY i.instructor_id, i.name, d.department_name
ORDER BY i.name;
