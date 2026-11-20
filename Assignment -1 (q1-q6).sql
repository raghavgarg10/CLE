--- Q1.1. Create, Load, Update and Roll Back the Course Batches Table ---

CREATE DATABASE EduLearnDB;
USE EduLearnDB;

CREATE TABLE course_batches
(
    batch_id INT PRIMARY KEY,
    subject_id VARCHAR(5) NOT NULL,
    batch_name VARCHAR(40) NOT NULL,
    start_date DATE NOT NULL,
    capacity INT CHECK (capacity > 0),
    trainer VARCHAR(40) NULL,
    status VARCHAR(10) DEFAULT 'Planned'
);

--- Step 1 – Insert the four rows ---

INSERT INTO course_batches
(batch_id, subject_id, batch_name, start_date, capacity, trainer)
VALUES
(1, 'S01', 'SQL Morning Batch', '2026-04-01', 30, NULL),
(2, 'S02', 'Python Weekend Batch', '2026-04-05', 25, 'Ritu Sharma'),
(3, 'S03', 'Visualization Evening', '2026-05-10', 20, NULL),
(4, 'S01', 'SQL Evening Batch', '2026-03-20', 30, 'Amit Bansal');

--- Step 2 – Try to insert batch 5 ---

INSERT INTO course_batches
(batch_id, subject_id, batch_name, start_date, capacity, trainer)
VALUES
(5, 'S04', 'Stats Crash Course', '2026-04-15', 0, NULL);

--- Step 3 – Assign trainer ----

UPDATE course_batches
SET trainer = 'Neha Joshi'
WHERE batch_id = 1;

UPDATE course_batches
SET trainer = 'Ritu Sharma'
WHERE batch_id = 3;

--- Step 4 – Start a transaction ---

BEGIN TRANSACTION;

DELETE FROM course_batches
WHERE status = 'Planned';

ROLLBACK TRANSACTION;

--- Step 5 – Set status = 'Open'--- 

UPDATE course_batches
SET status = 'Open'
WHERE start_date <= '2026-04-01';

SELECT * FROM course_batches;

--------- Q1.2. Admissions Desk List for Jaipur and Delhi ------

CREATE TABLE students
(
    student_id INT PRIMARY KEY,
    student_name VARCHAR(50),
    gender CHAR(1),
    city VARCHAR(30),
    email VARCHAR(100),
    phone VARCHAR(15),
    dob DATE NULL,
    join_date DATE
);

INSERT INTO students
(student_id, student_name, gender, city, email, phone, dob, join_date)
VALUES
(101, 'aarav sharma', 'M', 'Jaipur', 'aarav.sharma@gmail.com', '9876543210', '2004-05-12', '2026-01-05'),
(102, 'Diya Patel', 'F', 'Ahmedabad', 'diya.patel@yahoo.com', NULL, '2003-11-23', '2026-01-10'),
(103, 'Kabir Singh', 'M', 'Delhi', NULL, '9812345678', '2004-02-02', '2026-01-18'),
(104, 'Meera Iyer', 'F', 'Chennai', 'meera.iyer@outlook.com', '9900112233', NULL, '2026-02-03'),
(105, 'rohan VERMA', 'M', 'Jaipur', 'rohan.verma@gmail.com', '9811122233', '2005-07-30', '2026-02-14'),
(106, 'Sana Khan', 'F', 'Delhi', NULL, NULL, NULL, '2026-02-20'),
(107, 'Ishaan Gupta', 'M', 'Pune', 'ishaan.gupta@gmail.com', '9822001100', '2004-09-09', '2026-03-01'),
(108, 'Ananya Rao', 'F', NULL, NULL, NULL, '2003-12-19', '2026-03-05'),
(109, 'Vikram Joshi', 'M', 'Jaipur', 'vikram.joshi@yahoo.com', '9876501234', '2004-01-25', '2026-03-11'),
(110, 'Neha Kapoor', 'F', 'Mumbai', 'neha.kapoor@gmail.com', '9800098000', '2005-03-14', '2026-03-20');

SELECT * FROM students;

----- Query - 1 city (Jaipur and Delhi) ---------
SELECT
    student_id,
    student_name,
    city,
    join_date
FROM students
WHERE city IN ('Jaipur', 'Delhi')
AND join_date BETWEEN '2026-02-01' AND '2026-03-31'
ORDER BY join_date DESC;

------Query - 2 All distinct cities------------

SELECT DISTINCT city
FROM students
WHERE city IS NOT NULL
ORDER BY city;

---------Q1.3. Clean Student Contact Details with Built-in Functions ----------

SELECT
    student_id,
    UPPER(LTRIM(RTRIM(student_name))) AS clean_name,

    CASE
        WHEN email IS NULL THEN 'Not Provided'
        ELSE LEFT(email, CHARINDEX('@', email) - 1)
    END AS email_user,

    CASE
        WHEN email IS NULL THEN 'Not Provided'
        ELSE SUBSTRING(email, CHARINDEX('@', email) + 1, LEN(email))
    END AS email_domain,

    CASE
        WHEN phone IS NULL THEN 'Not Provided'
        ELSE CONCAT('XXXXXX', RIGHT(phone, 4))
    END AS masked_phone,

    DATENAME(MONTH, join_date) AS join_month,

    DATEDIFF(DAY, join_date, '2026-10-01') AS days_with_us

FROM students
ORDER BY student_id;

---------------- Q1.4. Classify Incomplete Records Without Treating NULL as Zero ----------- 

CREATE TABLE fee_payments
(
    payment_id VARCHAR(5) PRIMARY KEY,
    student_id INT,
    subject_id VARCHAR(5),
    payment_date DATE,
    amount DECIMAL(10,2) NULL,
    status VARCHAR(20)
);

INSERT INTO fee_payments
(payment_id, student_id, subject_id, payment_date, amount, status)
VALUES
('P01', 101, 'S01', '2026-01-06', 4000, 'Success'),
('P02', 101, 'S02', '2026-01-20', 5000, 'Success'),
('P03', 102, 'S01', '2026-01-11', 4000, 'Failed'),
('P04', 102, 'S01', '2026-01-12', 4000, 'Success'),
('P05', 103, 'S02', '2026-01-19', 2500, 'Success'),
('P06', 103, 'S03', '2026-02-01', 3500, 'Success'),
('P07', 104, 'S01', '2026-02-04', 4000, 'Success'),
('P08', 105, 'S02', '2026-02-15', 5000, 'Success'),
('P09', 105, 'S04', '2026-02-16', NULL, 'Pending'),
('P10', 103, 'S02', '2026-02-19', 2500, 'Success'),
('P11', 107, 'S01', '2026-03-02', 4000, 'Success'),
('P12', 107, 'S02', '2026-03-03', 5000, 'Refunded'),
('P13', 108, 'S03', '2026-03-06', 3500, 'Success'),
('P14', 109, 'S01', '2026-03-12', 4000, 'Success'),
('P15', 110, 'S05', '2026-03-21', 4500, 'Success');

SELECT * FROM fee_payments;

-----------Part A – Student profile status--------

SELECT
    student_id,
    student_name,

    CASE WHEN email IS NULL THEN 1 ELSE 0 END +
    CASE WHEN phone IS NULL THEN 1 ELSE 0 END +
    CASE WHEN city IS NULL THEN 1 ELSE 0 END +
    CASE WHEN dob IS NULL THEN 1 ELSE 0 END
    AS missing_fields,

    CASE
        WHEN email IS NULL AND phone IS NULL
            THEN 'Contact Missing'
        WHEN email IS NOT NULL
         AND phone IS NOT NULL
         AND city IS NOT NULL
         AND dob IS NOT NULL
            THEN 'Complete'
        ELSE 'Partially Complete'
    END AS profile_status

FROM students
ORDER BY student_id;

-----------Part B – Payment classification----------

SELECT
    payment_id,
    student_id,
    amount,
    status,

    CASE
        WHEN amount IS NULL
            THEN 'Amount Missing'
        WHEN status <> 'Success'
            THEN 'Not Collected'
        ELSE 'Collected'
    END AS payment_class

FROM fee_payments
ORDER BY payment_id;

----------Part C: Average Payment Check----------------

SELECT
    CAST(AVG(amount) AS DECIMAL(10,2))
        AS avg_amount_correct,

    CAST(AVG(ISNULL(amount, 0)) AS DECIMAL(10,2))
        AS avg_amount_wrong

FROM fee_payments;

----------------Q1.5. Calculate Subject Demand ------------------------

CREATE TABLE subjects
(
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50),
    fee INT,
    max_seats INT
);

INSERT INTO subjects
(subject_id, subject_name, fee, max_seats)
VALUES
('S01', 'SQL Fundamentals', 4000, 30),
('S02', 'Python Programming', 5000, 30),
('S03', 'Data Visualization', 3500, 20),
('S04', 'Statistics', 3000, 25),
('S05', 'Cloud Basics', 4500, 20),
('S06', 'Machine Learning', 6000, 15);

SELECT * FROM subjects;

CREATE TABLE enrollments
(
    enrollment_id VARCHAR(5) PRIMARY KEY,
    student_id INT,
    subject_id VARCHAR(5),
    enroll_date DATE
);

INSERT INTO enrollments
(enrollment_id, student_id, subject_id, enroll_date)
VALUES
('E01', 101, 'S01', '2026-01-06'),
('E02', 101, 'S02', '2026-01-06'),
('E03', 102, 'S01', '2026-01-11'),
('E04', 103, 'S02', '2026-01-19'),
('E05', 103, 'S03', '2026-02-01'),
('E06', 104, 'S01', '2026-02-04'),
('E07', 105, 'S02', '2026-02-15'),
('E08', 105, 'S04', '2026-02-15'),
('E09', 107, 'S01', '2026-03-02'),
('E10', 107, 'S02', '2026-03-02'),
('E11', 108, 'S03', '2026-03-06'),
('E12', 109, 'S01', '2026-03-12'),
('E13', 110, 'S05', '2026-03-21'),
('E14', 112, 'S02', '2026-03-25');

SELECT * FROM enrollments;

---------- Step 1- Calculate Subject Demand --------------

SELECT
    s.subject_id,
    s.subject_name,

    COUNT(DISTINCT st.student_id) AS enrolled_students,

    s.max_seats - COUNT(DISTINCT st.student_id)
        AS seats_left,

    CASE
        WHEN COUNT(DISTINCT st.student_id) >= 4
            THEN 'High'

        WHEN COUNT(DISTINCT st.student_id) BETWEEN 2 AND 3
            THEN 'Medium'

        WHEN COUNT(DISTINCT st.student_id) = 1
            THEN 'Low'

        ELSE 'No Demand'
    END AS demand_level

FROM subjects s

LEFT JOIN enrollments e
    ON s.subject_id = e.subject_id

LEFT JOIN students st
    ON e.student_id = st.student_id

GROUP BY
    s.subject_id,
    s.subject_name,
    s.max_seats

ORDER BY
    enrolled_students DESC,
    s.subject_id;


-----------Q1.6. Calculate Monthly Revenue ------------------

-----------Step 1 – Monthly Revenue Query-----------------
SELECT
    CONVERT(VARCHAR(7), payment_date, 120) AS pay_month,

    SUM(CASE
        WHEN status = 'Success' THEN 1
        ELSE 0
    END) AS successful_payments,

    SUM(CASE
        WHEN status = 'Success' THEN amount
        ELSE 0
    END) AS total_revenue,

    AVG(CASE
        WHEN status = 'Success' THEN amount
    END) AS avg_payment,

    SUM(CASE
        WHEN status <> 'Success' THEN 1
        ELSE 0
    END) AS other_payments

FROM fee_payments

GROUP BY CONVERT(VARCHAR(7), payment_date, 120)

HAVING SUM(CASE
    WHEN status = 'Success' THEN amount
    ELSE 0
END) >= 15000

ORDER BY pay_month;

-----Step 2 – Revenue by Subject Query--------

SELECT
    s.subject_name,

    SUM(fp.amount) AS total_revenue

FROM subjects s

INNER JOIN fee_payments fp
    ON s.subject_id = fp.subject_id

WHERE fp.status = 'Success'

GROUP BY
    s.subject_id,
    s.subject_name

HAVING SUM(fp.amount) > 8000

ORDER BY total_revenue DESC;