# University Information System - SQL Database Checkpoint

## Overview

This project implements a normalized relational database (3NF - Third Normal Form) for a university information system that manages students, instructors, courses, departments, and enrollments.

---

## STEP 1: SCHEMA DESIGN & NORMALIZATION PRINCIPLES

### Database Tables Structure

#### 1. **DEPARTMENTS** (Supporting Entity)

```
department_id (PK) | department_name | created_date
```

- **Purpose**: Store department information (CS, Math, Engineering)
- **Primary Key**: department_id (auto-increment)
- **Constraints**: department_name is UNIQUE to prevent duplicates
- **Normalization**: Separated into its own table to avoid data redundancy

#### 2. **STUDENTS** (Core Entity)

```
student_id (PK) | name | email | age | enrollment_date
```

- **Primary Key**: student_id (auto-increment)
- **Constraints**:
  - `email` is UNIQUE (no two students can have the same email)
  - `age` has CHECK constraint (age > 17) - students must be 18+
  - All fields are NOT NULL
- **Normalization**: 3NF compliance - each attribute is atomic and depends on the primary key

#### 3. **INSTRUCTORS** (Core Entity)

```
instructor_id (PK) | name | department_id (FK) | email | hire_date
```

- **Primary Key**: instructor_id (auto-increment)
- **Foreign Key**: department_id references DEPARTMENTS(department_id)
  - ON DELETE RESTRICT: Cannot delete a department if instructors are assigned
- **Constraints**: email is UNIQUE
- **Normalization**: Department info stored as a reference, not duplicate data

#### 4. **COURSES** (Core Entity)

```
course_id (PK) | title | credits | instructor_id (FK) | department_id (FK) | created_date
```

- **Primary Key**: course_id (auto-increment)
- **Foreign Keys**:
  - instructor_id references INSTRUCTORS(instructor_id)
  - department_id references DEPARTMENTS(department_id)
- **Constraints**:
  - title is UNIQUE (no duplicate course titles)
  - credits CHECK constraint (between 1 and 4)
- **Normalization**: Instructor and department info stored as references only

#### 5. **ENROLLMENTS** (Junction Table - Many-to-Many Relationship)

```
enrollment_id (PK) | student_id (FK) | course_id (FK) | grade | enrollment_date
```

- **Purpose**: Links students to courses (many-to-many relationship)
- **Primary Key**: enrollment_id (auto-increment)
- **Foreign Keys**:
  - student_id references STUDENTS(student_id) with ON DELETE CASCADE
  - course_id references COURSES(course_id) with ON DELETE CASCADE
- **Constraints**:
  - grade CHECK constraint (A, B, C, D, F, I only)
  - UNIQUE(student_id, course_id) - composite key prevents duplicate enrollments
- **Normalization**: Separates the many-to-many relationship, achieving 3NF

---

## NORMALIZATION ANALYSIS

### Why This Design Achieves 3NF:

#### **First Normal Form (1NF)** ✓

- All attributes contain atomic (indivisible) values
- No repeating groups or arrays
- Each cell contains only a single value

#### **Second Normal Form (2NF)** ✓

- Satisfies 1NF
- All non-key attributes depend on the ENTIRE primary key (not just part of it)
- No partial dependencies exist

#### **Third Normal Form (3NF)** ✓

- Satisfies 2NF
- All non-key attributes depend ONLY on the primary key, not on other non-key attributes
- No transitive dependencies (e.g., StudentID → AdvisorID → AdvisorDept is avoided)
- Separate tables for DEPARTMENTS eliminate redundancy

### Key Design Decisions:

1. **Separate DEPARTMENTS Table**: Prevents storing the same department name multiple times
2. **Junction Table (ENROLLMENTS)**: Properly handles many-to-many relationship between students and courses
3. **Foreign Key Constraints**: Ensures referential integrity
4. **UNIQUE Constraints**: Prevents duplicate data (emails, course titles, department names)
5. **CHECK Constraints**: Ensures data validity (age > 17, valid grades, credits in range)
6. **CASCADE Delete on Enrollments**: When a student or course is deleted, associated enrollments are removed automatically
7. **RESTRICT Delete on Courses/Instructors**: Prevents deleting a department or instructor still in use

---

## STEP 2: SQL TABLE CREATION

All table creation statements are included in the `university_system.sql` file with:

- Primary keys defined with auto-increment
- Foreign key relationships with appropriate delete rules
- CHECK constraints for data validation
- UNIQUE constraints to prevent duplicates
- NOT NULL constraints for required fields
- DEFAULT values for timestamp fields

---

## STEP 3: SAMPLE DATA

### Inserted Data:

- **3 Departments**: Computer Science, Mathematics, Engineering
- **3 Students**: Alice Johnson, Bob Smith, Charlie Davis (all age 18+)
- **3 Instructors**: Dr. Sarah Wilson, Dr. Michael Brown, Dr. Emily Chen
- **3 Courses**: Database Systems, Calculus II, Advanced Mechanics
- **4 Enrollment Records**:
  - Alice: Database Systems (A), Calculus II (B)
  - Bob: Database Systems (B)
  - Charlie: Advanced Mechanics (A)

---

## STEP 4: QUERY EXECUTION

### Query 1: Students Enrolled in "Database Systems"

```sql
SELECT DISTINCT s.student_id, s.name, s.email, c.title, e.grade
FROM STUDENTS s
INNER JOIN ENROLLMENTS e ON s.student_id = e.student_id
INNER JOIN COURSES c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems'
ORDER BY s.name;
```

**Expected Result**: Alice Johnson (A), Bob Smith (B)

### Query 2: All Courses with Instructor Names

```sql
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name, d.department_name
FROM COURSES c
INNER JOIN INSTRUCTORS i ON c.instructor_id = i.instructor_id
INNER JOIN DEPARTMENTS d ON c.department_id = d.department_id
ORDER BY c.title;
```

**Expected Result**: All courses with assigned instructors

### Query 3: Students NOT Enrolled in Any Course

```sql
SELECT s.student_id, s.name, s.email, s.age
FROM STUDENTS s
LEFT JOIN ENROLLMENTS e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.name;
```

**Expected Result**: Empty (all sample students are enrolled)

### Query 4: Update Student Email

```sql
UPDATE STUDENTS
SET email = 'alice.johnson.updated@university.edu'
WHERE student_id = 1;
```

**Verification**: SELECT student_id, name, email FROM STUDENTS WHERE student_id = 1;

### Query 5: Delete a Course

```sql
DELETE FROM COURSES WHERE course_id = 3;
```

**Note**: CASCADE constraint automatically deletes associated enrollment records
**Verification**: Select remaining courses to confirm deletion

---

## HOW TO USE WITH SQLite EXTENSION

1. **Open the SQL file** in VS Code
2. **Execute the entire file** or run sections individually:
   - Run Schema Creation (Step 2) first
   - Then run Data Insertion (Step 3)
   - Then run Queries (Step 4)
3. **View Results** in the SQLite extension's output panel
4. **Modify & Experiment**: Feel free to add more data or write additional queries

---

## CONSTRAINTS REFERENCE

| Constraint Type    | Example                                         | Purpose                                    |
| ------------------ | ----------------------------------------------- | ------------------------------------------ |
| PRIMARY KEY        | student_id INTEGER PRIMARY KEY                  | Uniquely identifies each record            |
| FOREIGN KEY        | FOREIGN KEY (dept_id) REFERENCES DEPARTMENTS    | Maintains referential integrity            |
| UNIQUE             | email TEXT UNIQUE                               | Ensures no duplicate values                |
| NOT NULL           | name TEXT NOT NULL                              | Field is required                          |
| CHECK              | age > 17                                        | Validates data meets criteria              |
| DEFAULT            | created_date DATETIME DEFAULT CURRENT_TIMESTAMP | Provides default value                     |
| UNIQUE (Composite) | UNIQUE(student_id, course_id)                   | Combination of fields must be unique       |
| CASCADE            | ON DELETE CASCADE                               | Child records deleted when parent deleted  |
| RESTRICT           | ON DELETE RESTRICT                              | Parent cannot be deleted if children exist |

---

## ADDITIONAL QUERIES PROVIDED

The SQL file includes bonus queries for:

- Complete enrollment details
- Student enrollment summary (courses per student)
- Instructor course load analysis

These demonstrate more complex queries using JOINs, GROUP BY, and aggregate functions.

---

## Files Included

- `university_system.sql` - Complete SQL code with schema, data, and queries
- `README.md` - This documentation file

---

## For Debugging/Learning

If you encounter any issues:

1. Check constraint violations (e.g., age < 18 on student insert)
2. Verify foreign key references are correct
3. Review the normalization diagram above to understand the relationships
4. Use SELECT statements to view data at each step

Enjoy your SQL learning!
