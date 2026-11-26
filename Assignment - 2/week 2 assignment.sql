CREATE TABLE author (
    author_id INT PRIMARY KEY,
    author_name VARCHAR(100)
);
INSERT INTO author VALUES
(1, 'Anita Rao'),
(2, 'Dev Malhotra'),
(3, 'Kiran Sethi'),
(4, 'Leela Thomas');

CREATE TABLE book (
    book_id INT PRIMARY KEY,
    author_id INT,
    title VARCHAR(150),
    publish_year INT,
    FOREIGN KEY (author_id) REFERENCES author(author_id)
);

INSERT INTO book VALUES
(101, 1, 'The Monsoon Letters', 2015),
(102, 1, 'City of Lanterns', 2018),
(103, 2, 'Code of the Hills', 2012),
(104, 3, 'The Last Tea Garden', 2019),
(105, 4, 'Silent Harbour', 2016),
(106, 2, 'Paper Kites', 2020);

CREATE TABLE adaptation (
    book_id INT PRIMARY KEY,
    type VARCHAR(20),
    title VARCHAR(150),
    release_year INT,
    rating DECIMAL(4,2),
    FOREIGN KEY (book_id) REFERENCES book(book_id)
);

INSERT INTO adaptation VALUES
(101, 'Movie', 'Monsoon Letters', 2017, 8.10),
(102, 'Series', 'Lanterns', 2024, 7.90),
(103, 'Movie', 'Hill Code', 2014, 7.00),
(104, 'Series', 'Tea Garden', 2022, 8.60),
(105, 'Movie', 'Harbour', 2018, 6.50),
(106, 'Movie', 'Kites', 2021, 7.40);

CREATE TABLE book_review (
    review_id INT PRIMARY KEY,
    book_id INT,
    rating INT,
    FOREIGN KEY (book_id) REFERENCES book(book_id)
);

INSERT INTO book_review VALUES
(1, 101, 7),
(2, 101, 8),
(3, 102, 6),
(4, 102, 7),
(5, 103, 8),
(6, 103, 7),
(7, 103, 9),
(8, 104, 8),
(9, 104, 8),
(10, 105, 6),
(11, 105, 7),
(12, 106, 7),
(13, 106, 7),
(14, 106, 7);

SELECT
    b.title AS book_title,
    a.title AS adaptation_title,
    a.release_year AS adaptation_year,
    b.publish_year AS publication_year,
    au.author_name,

    CAST(
        AVG(CAST(br.rating AS DECIMAL(10,2)))
        AS DECIMAL(4,2)
    ) AS book_rating,

    a.rating AS adaptation_rating

FROM book b

INNER JOIN author au
    ON b.author_id = au.author_id

INNER JOIN adaptation a
    ON b.book_id = a.book_id

INNER JOIN book_review br
    ON b.book_id = br.book_id

GROUP BY
    b.book_id,
    b.title,
    a.title,
    a.release_year,
    b.publish_year,
    au.author_name,
    a.rating

HAVING
    AVG(CAST(br.rating AS DECIMAL(10,2))) < a.rating
    AND ABS(a.release_year - b.publish_year) <= 4

ORDER BY
    b.title ASC;

    ---------------------------------
create table customers (
customer_id varchar(10) primary key, 
customer_name varchar(50), 
city varchar(30), 
signup_date date);

insert into customers values
('C01','Rahul Mehta','Jaipur','2025-11-02'),
('C02','Priya Nair','Kochi','2025-12-15'),
('C03','Arjun Das','Kolkata','2026-01-08'),
('C04','Fatima Sheikh','Mumbai','2026-01-20'),
('C05','Karan Malhotra','Delhi','2026-02-11'),
('C06','Sneha Kulkarni','Pune','2026-02-25');

create table orders (
order_id int primary key, 
customer_id varchar(10), 
order_date date, 
status varchar(20));

insert into orders values
(1001,'C01','2026-03-02','Delivered'),
(1002,'C02','2026-03-03','Delivered'),
(1003,'C01','2026-03-10','Delivered'),
(1004,'C03','2026-03-12','Cancelled'),
(1005,'C04','2026-03-15','Shipped'),
(1006,'C05','2026-03-18','Delivered'),
(1007,'C01','2026-04-01','Shipped'),
(1008,'C06','2026-04-03','Pending');

create table order_items (order_id int, product_id varchar(10), qty int, unit_price int);
insert into order_items values
(1001,'P1',2,799),
(1001,'P3',5,120),
(1002,'P2',1,1999),
(1003,'P4',2,250),
(1003,'P6',1,499),
(1004,'P5',1,1499),
(1005,'P1',1,799),
(1005,'P2',1,1999),
(1005,'P3',10,120),
(1006,'P6',3,499),
(1007,'P5',1,1499),
(1008,'P4',4,250);

CREATE FUNCTION dbo.fn_format_us_date
(
    @input_date DATETIME
)
RETURNS VARCHAR(10)
AS
BEGIN
    RETURN CONVERT(VARCHAR(10), @input_date, 101);
END;
GO

CREATE PROCEDURE dbo.sp_customer_orders
    @customer_id VARCHAR(10),
    @order_count INT OUTPUT,
    @total_value DECIMAL(10,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SET @order_count = 0;
    SET @total_value = 0;

    SELECT
        o.order_id,
        dbo.fn_format_us_date(o.order_date) AS order_date_us,
        o.status,
        ISNULL(SUM(oi.qty * oi.unit_price), 0) AS order_value

    FROM orders o

    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.customer_id = @customer_id
      AND o.status <> 'Cancelled'

    GROUP BY
        o.order_id,
        o.order_date,
        o.status

    ORDER BY o.order_id;

    SELECT
        @order_count = COUNT(DISTINCT o.order_id),
        @total_value = ISNULL(SUM(oi.qty * oi.unit_price), 0)

    FROM orders o

    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.customer_id = @customer_id
      AND o.status <> 'Cancelled';
END;
GO


DECLARE @cnt INT, @val DECIMAL(10,2);

EXEC dbo.sp_customer_orders
    'C01', @cnt OUTPUT, @val OUTPUT;

SELECT @cnt AS order_count,
       @val AS total_value;




CREATE TABLE datepro
(
    id INT,
    Dateint INT,
    Datentime VARCHAR(50)
);
GO

INSERT INTO datepro (id, Dateint, Datentime)
VALUES
(101, 20220510, '2022-05-10T09:30:00+05:30'),
(102, 20220227, '2022-02-27T18:45:00+05:30'),
(103, 20220925, '2022-09-25T12:16:00+05:30'),
(104, 20221229, '2022-12-29T07:05:00+05:30'),
(105, 20221228, '2022-12-28T11:29:00+05:30');

CREATE TABLE datepro_data
(
    id INT,
    Dateint INT,
    Datentime VARCHAR(30),
    Dates DATE
);
GO

CREATE PROCEDURE sp_dateproc
    @ids VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE datepro_data;
    WITH src AS
    (
        SELECT
            d.id,
            d.Dateint,
            REPLACE(LEFT(d.Datentime, 16), 'T', ' ') AS dt_clean,
            CAST(CAST(d.Dateint AS VARCHAR(8)) AS DATE) AS d1,
            EOMONTH(CAST(CAST(d.Dateint AS VARCHAR(8)) AS DATE)) AS d2
        FROM datepro d
        WHERE d.id IN
        (
            SELECT CAST(TRIM(value) AS INT)
            FROM STRING_SPLIT(@ids, ',')
        )
    ),
    cal AS
    (
        SELECT
            id, Dateint, dt_clean, d1 AS dt, d2
        FROM src
        UNION ALL

        SELECT
            id,
            Dateint,
            dt_clean,
            DATEADD(DAY, 1, dt),
            d2
        FROM cal
        WHERE dt < d2
    )

    INSERT INTO datepro_data
        (id, Dateint, Datentime, Dates)
    SELECT
        id, Dateint, dt_clean, dt
    FROM cal
    OPTION (MAXRECURSION 0);

    SELECT *
    FROM datepro_data
    ORDER BY id, Dates;
END;
GO
EXEC sp_dateproc '101,102,104';

EXEC sp_dateproc '103,105';
GO

------------------------------------------
create table StudentDetails (
    StudentId int primary key,
    StudentName varchar(50),
    GPA decimal(4, 2),
    Branch varchar(20),
    Section char(1)
);

insert into StudentDetails values
(159103036, 'Mohit Agarwal', 8.90, 'CCE', 'A'),
(159103037, 'Rohit Agarwal', 5.20, 'CCE', 'A'),
(159103038, 'Shohit Garg', 7.10, 'CCE', 'B'),
(159103039, 'Mrinal Malhotra', 7.90, 'CCE', 'A'),
(159103040, 'Mehreet Singh', 5.60, 'CCE', 'A'),
(159103041, 'Arjun Tehlan', 9.20, 'CCE', 'B');

create table SubjectDetails (
    SubjectId varchar(10) primary key,
    SubjectName varchar(60),
    MaxSeats int,
    RemainingSeats int
);

insert into SubjectDetails values
('PO1491', 'Basics of Political Science', 60, 2),
('PO1492', 'Basics of Accounting', 120, 1),
('PO1493', 'Basics of Financial Markets', 90, 1),
('PO1494', 'Eco philosophy', 60, 1),
('PO1495', 'Automotive Trends', 60, 0);

create table StudentPreference (
    StudentId int references StudentDetails(StudentId),
    SubjectId varchar(10) references SubjectDetails(SubjectId),
    Preference int,
    primary key (StudentId, SubjectId)
);

insert into StudentPreference values
(159103036,'PO1491',1),(159103036,'PO1492',2),(159103036,'PO1493',3),(159103036,'PO1494',4),(159103036,'PO1495',5),
(159103037,'PO1494',1),(159103037,'PO1495',2),(159103037,'PO1492',3),(159103037,'PO1491',4),(159103037,'PO1493',5),
(159103038,'PO1492',1),(159103038,'PO1491',2),(159103038,'PO1494',3),(159103038,'PO1495',4),(159103038,'PO1493',5),
(159103039,'PO1491',1),(159103039,'PO1492',2),(159103039,'PO1495',3),(159103039,'PO1493',4),(159103039,'PO1494',5),
(159103040,'PO1492',1),(159103040,'PO1494',2),(159103040,'PO1491',3),(159103040,'PO1493',4),(159103040,'PO1495',5),
(159103041,'PO1491',1),(159103041,'PO1493',2),(159103041,'PO1492',3),(159103041,'PO1494',4),(159103041,'PO1495',5);

CREATE TABLE Allotments
(
    SubjectId VARCHAR(10),
    StudentId INT
);

CREATE TABLE UnallotedStudents
(
    StudentId INT
);


CREATE PROCEDURE dbo.sp_allot_subjects
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE Allotments;
    TRUNCATE TABLE UnallotedStudents;

    -- Reset remaining seats
    UPDATE SubjectDetails
    SET RemainingSeats =
        CASE
            WHEN SubjectId = 'PO1491' THEN 2
            WHEN SubjectId = 'PO1492' THEN 1
            WHEN SubjectId = 'PO1493' THEN 1
            WHEN SubjectId = 'PO1494' THEN 1
            WHEN SubjectId = 'PO1495' THEN 0
        END;

    DECLARE @sid BIGINT;
    DECLARE @subid VARCHAR(10);
    DECLARE @done BIT;

    DECLARE st_cur CURSOR FOR
        SELECT StudentId
        FROM StudentDetails
        ORDER BY GPA DESC, StudentId;

    OPEN st_cur;
    FETCH NEXT FROM st_cur INTO @sid;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @done = 0;

        DECLARE pr_cur CURSOR FOR
            SELECT SubjectId
            FROM StudentPreference
            WHERE StudentId = @sid
            ORDER BY Preference;

        OPEN pr_cur;
        FETCH NEXT FROM pr_cur INTO @subid;

        WHILE @@FETCH_STATUS = 0 AND @done = 0
        BEGIN
            IF EXISTS
            (
                SELECT 1
                FROM SubjectDetails
                WHERE SubjectId = @subid
                  AND RemainingSeats > 0
            )
            BEGIN
                UPDATE SubjectDetails
                SET RemainingSeats = RemainingSeats - 1
                WHERE SubjectId = @subid;

                INSERT INTO Allotments (SubjectId, StudentId)
                VALUES (@subid, @sid);

                SET @done = 1;
            END;

            FETCH NEXT FROM pr_cur INTO @subid;
        END;

        CLOSE pr_cur;
        DEALLOCATE pr_cur;

        IF @done = 0
        BEGIN
            INSERT INTO UnallotedStudents (StudentId)
            VALUES (@sid);
        END;

        FETCH NEXT FROM st_cur INTO @sid;
    END;

    CLOSE st_cur;
    DEALLOCATE st_cur;
END;
GO

EXEC dbo.sp_allot_subjects;
GO

SELECT * FROM Allotments;

SELECT * FROM UnallotedStudents;

SELECT * FROM SubjectDetails;