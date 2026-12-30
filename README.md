# Day 30 — ER Modelling (Entity-Relationship Modelling) in MySQL

Entity-Relationship (ER) Modelling is a conceptual database design technique used to visually represent data, its structure, and the relationships between different data objects before implementing them in a relational database management system (RDBMS) like MySQL.

---

## 1. Core Components of an ER Model

### A. Entities
An **Entity** is a real-world object or concept that can be distinctly identified (e.g., `Student`, `Course`, `Department`).
- **Strong Entity:** Has its own primary key and can exist independently (e.g., `Student` with `student_id`).
- **Weak Entity:** Does not have a primary key of its own; it depends on a strong (identifying) entity and uses a **partial key** + the owner's primary key (e.g., `Dependent` of an `Employee`, or `CourseSection` of a `Course`).

### B. Attributes
Attributes describe the properties of an entity:
- **Simple (Atomic) Attribute:** Cannot be divided further (e.g., `age`, `email`).
- **Composite Attribute:** Can be broken into smaller sub-parts (e.g., `full_name` → `first_name`, `last_name`; `address` → `street`, `city`, `zip`).
- **Derived Attribute:** Computed from other attributes (e.g., `age` derived from `date_of_birth`).
- **Multivalued Attribute:** Can hold multiple values for a single entity (e.g., `phone_numbers`). In MySQL, this is normalized into a separate table.
- **Key Attribute:** Uniquely identifies an entity instance (e.g., `student_id`).

### C. Relationships
A **Relationship** represents an association between two or more entities.
- **Unary (Recursive):** An entity relates to itself (e.g., `Instructor` mentors another `Instructor`).
- **Binary:** Association between two entities (e.g., `Student` enrolls in `Course`).
- **Ternary:** Association among three entities simultaneously (e.g., `Supplier` supplies `Part` to `Project`).

---

## 2. Cardinality & Participation Constraints

**Cardinality** defines the numerical relationship between instances of entities:
- **One-to-One (1:1):** One instance of A relates to at most one instance of B (e.g., `Student` ↔ `StudentProfile`).
- **One-to-Many (1:N):** One instance of A relates to many instances of B (e.g., `Department` → `Instructor`).
- **Many-to-Many (M:N):** Many instances of A relate to many instances of B (e.g., `Student` ↔ `Course`).

**Participation:**
- **Total Participation (Mandatory):** Every entity instance must participate in the relationship (implemented using `NOT NULL` on the foreign key).
- **Partial Participation (Optional):** Participation is optional (foreign key allows `NULL`).

---

## 3. Mapping ER Diagrams to MySQL Tables

| ER Concept | Relational Mapping in MySQL |
| :--- | :--- |
| **Strong Entity** | Create a table with all simple attributes and set the `PRIMARY KEY`. |
| **Weak Entity** | Create a table with its partial key + owner's `PRIMARY KEY` as a composite `PRIMARY KEY`, and add a `FOREIGN KEY` with `ON DELETE CASCADE`. |
| **1:1 Relationship** | Place the `PRIMARY KEY` of one table as a `FOREIGN KEY` with a `UNIQUE` constraint in the other table. |
| **1:N Relationship** | Place the `PRIMARY KEY` of the "1" side as a `FOREIGN KEY` in the "N" side table. |
| **M:N Relationship** | Create a **junction (bridge) table** containing the `PRIMARY KEY`s of both tables as `FOREIGN KEY`s (forming a composite `PRIMARY KEY`). |
| **Multivalued Attribute** | Create a separate table with the attribute and a `FOREIGN KEY` referencing the parent entity. |
| **Unary (Self) Relationship** | Add a `FOREIGN KEY` column in the same table referencing its own `PRIMARY KEY`. |

---

## 4. Example ER Diagram (University Database)

```mermaid
erDiagram
    DEPARTMENT ||--o{ INSTRUCTOR : employs
    INSTRUCTOR ||--o{ INSTRUCTOR : mentors
    STUDENT ||--|| STUDENT_PROFILE : has
    STUDENT ||--o{ ENROLLMENT : registers
    COURSE ||--o{ ENROLLMENT : includes
    COURSE ||--o{ COURSE_SECTION : offers

    DEPARTMENT {
        int dept_id PK
        string dept_name
    }
    INSTRUCTOR {
        int instructor_id PK
        string name
        int dept_id FK
        int mentor_id FK
    }
    STUDENT {
        int student_id PK
        string first_name
        string last_name
        string email
    }
    STUDENT_PROFILE {
        int profile_id PK
        int student_id FK
        date date_of_birth
        string address
    }
    COURSE {
        int course_id PK
        string course_code
        string title
    }
    COURSE_SECTION {
        int course_id PK, FK
        string section_no PK
        string semester
    }
    ENROLLMENT {
        int student_id PK, FK
        int course_id PK, FK
        date enrolled_at
        char grade
    }
```

---

## 5. SQL Implementation
See [`er_modelling_queries.sql`](./er_modelling_queries.sql) for the complete MySQL DDL, sample `INSERT` statements, and `JOIN` queries demonstrating each relationship type.
