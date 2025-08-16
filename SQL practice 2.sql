USE new_database;


CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    registration_date DATE
);

INSERT INTO students VALUES
(1, 'Aditi Sharma', 'aditi@example.com', '2023-01-10'),
(2, 'Rohan Mehta', 'rohan@example.com', '2023-01-15'),
(3, 'Neha Verma', 'neha@example.com', '2023-02-01'),
(4, 'Aman Singh', 'aman@example.com', '2023-02-20');


CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

INSERT INTO courses VALUES
(101, 'Python Basics', 'Programming', 100.00),
(102, 'Advanced SQL', 'Data', 150.00),
(103, 'Data Visualization', 'Design', 120.00),
(104, 'Machine Learning', 'AI', 200.00);


CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO enrollments VALUES
(1001, 1, 101, '2023-01-12'),
(1002, 2, 101, '2023-01-16'),
(1003, 2, 102, '2023-01-20'),
(1004, 3, 103, '2023-02-05'),
(1005, 4, 104, '2023-02-22'),
(1006, 1, 102, '2023-03-01');


CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    enrollment_id INT,
    amount_paid DECIMAL(10,2),
    payment_method VARCHAR(50),
    payment_date DATE,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);

INSERT INTO payments VALUES
(5001, 1001, 100.00, 'Credit Card', '2023-01-12'),
(5002, 1002, 100.00, 'UPI', '2023-01-16'),
(5003, 1003, 150.00, 'Credit Card', '2023-01-21'),
(5004, 1004, 120.00, 'Debit Card', '2023-02-06'),
(5005, 1005, 200.00, 'Credit Card', '2023-02-23'),
(5006, 1006, 150.00, 'PayPal', '2023-03-02');


-- Select all students who registered in January 2023.

SELECT name FROM STUDENTS 
WHERE registration_date BETWEEN '2023-01-01' AND '2023-01-31';


-- List all courses with their category and price.

SELECT * FROM courses;


-- Show all enrollments with enrollment dates.

SELECT enrollment_id, enrollment_date
FROM enrollments;


-- Find total number of students.

SELECT COUNT(*) AS TotalNoOfStudents
FROM students;


-- List all students along with the course names they enrolled in.

SELECT S.name AS StudentName, C.course_name AS Course
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses C ON C.course_id= E.course_id;


-- Show total revenue collected for each course.

SELECT 
    c.course_name,
    SUM(p.amount_paid) AS total_revenue
FROM 
    courses c
JOIN enrollments e ON c.course_id = e.course_id
JOIN payments p ON e.enrollment_id = p.enrollment_id
GROUP BY 
    c.course_name
ORDER BY SUM(p.amount_paid) DESC;


-- List the number of enrollments per course.

SELECT C.course_name, COUNT(E.enrollment_id) AS TotalEnrollments
FROM courses C
JOIN enrollments E
ON C.course_id= E.course_id
GROUP BY C.course_name;


-- Show each student's name, course name, and payment amount.

SELECT S.name, C.course_name, P.amount_paid
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses C ON C.course_id= E.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id;


-- Find students who enrolled in more than one course.

SELECT S.name AS StudentName, COUNT(C.course_name) AS NoOfCourse
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses C ON C.course_id= E.course_id
GROUP BY S.name
HAVING COUNT(C.course_name)>1;


-- Show average payment amount by payment method.

SELECT payment_method, ROUND(AVG(amount_paid),0) AS AveragePaymentAmount
FROM payments
GROUP BY payment_method;


-- Show students who paid more than the course price (possible error).

SELECT S.name, P.amount_paid
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses C ON C.course_id= E.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
WHERE C.price< P.amount_paid;


-- For each student, show their most expensive course.

SELECT
    student_name,
    course_name,
    price
FROM (
    SELECT 
        s.name AS student_name,
        c.course_name,
        c.price,
        ROW_NUMBER() OVER (PARTITION BY s.student_id ORDER BY c.price DESC) AS rn
    FROM 
        students s
    JOIN 
        enrollments e ON s.student_id = e.student_id
    JOIN 
        courses c ON e.course_id = c.course_id
) ranked
WHERE rn = 1;


-- Show top 2 most enrolled courses.

SELECT C.course_name, COUNT(E.enrollment_id) AS EnrolledCourse
FROM courses C 
JOIN enrollments E
ON C.course_id = E.course_id
GROUP BY C.course_name
ORDER BY COUNT(E.enrollment_id) DESC
LIMIT 2;


-- Using a window function, rank courses by total revenue.

SELECT C.course_name, SUM(P.amount_paid) AS TotalRevenue,
RANK() OVER(ORDER BY SUM(P.amount_paid) DESC)
FROM courses C
JOIN enrollments E ON C.course_id= E.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
GROUP BY C.course_name;


-- List students who haven’t enrolled in any course.

WITH student AS(
SELECT S.name AS StudentName, COUNT(C.course_name) AS Course
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses C ON C.course_id= E.course_id
GROUP BY S.name)
SELECT StudentName 
FROM student 
WHERE Course=0;


-- Show revenue per course category.

SELECT C.course_name, SUM(amount_paid) AS Revenue
FROM courses C
JOIN enrollments E ON C.course_id= E.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
GROUP BY C.course_name
ORDER BY SUM(amount_paid) DESC;


-- Find the first course enrolled by each student (use ROW_NUMBER).

WITH first AS(
SELECT S.name, C.course_name, E.enrollment_date,
ROW_NUMBER() OVER(PARTITION BY S.name ORDER BY E.enrollment_date) AS RN
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses C ON C.course_id= E.course_id
)
SELECT name AS Name, course_name AS FirstCourse
FROM first
WHERE RN= 1;


-- Identify students who enrolled but haven’t paid yet.

WITH Student AS(
SELECT S.name, E.enrollment_id, P.amount_paid
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
)
SELECT name
FROM Student
WHERE amount_paid= 0 OR amount_paid IS NULL;


-- For each month, show total payments made.

SELECT DATE_FORMAT(payment_date, '%M') AS Month, SUM(amount_paid) AS TotalPayments
FROM payments
GROUP BY DATE_FORMAT(payment_date, '%M');


-- Show student names and the number of unique payment methods they’ve used.

SELECT name, payment_method
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN payments P ON P.enrollment_id= E.enrollment_id;


-- Find the second most expensive course each student enrolled in.

SELECT
    student_name,
    course_name,
    price
FROM (
    SELECT 
        s.name AS student_name,
        c.course_name,
        c.price,
        ROW_NUMBER() OVER (
            PARTITION BY s.student_id 
            ORDER BY c.price DESC
        ) AS course_rank
    FROM 
        students s
    JOIN enrollments e ON s.student_id = e.student_id
    JOIN courses c ON e.course_id = c.course_id
) ranked_courses
WHERE course_rank = 2;


-- For each course, find the number of students who enrolled but did not complete payment.

WITH paid AS(
SELECT c.course_name, S.name, e.enrollment_id, P.amount_paid
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
)
SELECT course_name, name, 
CASE
WHEN amount_paid IS NOT NULL THEN 'Paid'
ELSE 'Not Paid'
END AS PaymentDetails
FROM paid;


-- Find all students who enrolled in both "Python Basics" and "Advanced SQL".

WITH STUDENT AS(
SELECT S.name, c.course_name
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE course_name IN ("Python Basics", "Advanced SQL"))
SELECT name
FROM STUDENT
GROUP BY name
HAVING COUNT(course_name)= 2;


-- List students who have only used one payment method across all their payments.

SELECT S.name
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
GROUP BY S.name
HAVING COUNT(payment_method)=1;


-- Find courses that have never been enrolled in.

SELECT c.course_name
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
GROUP BY c.course_name
HAVING COUNT(S.name)= 0;


-- For each student, calculate the total amount they paid and the number of courses they enrolled in — but only include students who enrolled in more than 1 course.

SELECT S.name, SUM(P.amount_paid) AS TotalAmount,
COUNT(c.course_name) AS NoOfCourse
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
GROUP BY S.name
HAVING COUNT(c.course_name)>= 2;


/* List students who have paid more than ₹250 in total, and the average price of courses they took.
Show for each month */

WITH student_monthly_payments AS (
    SELECT 
        s.student_id,
        s.name AS student_name,
        DATE_FORMAT(p.payment_date, '%Y-%m') AS payment_month,
        SUM(p.amount_paid) AS total_paid
    FROM 
        students s
    JOIN enrollments e ON s.student_id = e.student_id
    JOIN payments p ON e.enrollment_id = p.enrollment_id
    GROUP BY 
        s.student_id, student_name, payment_month
    HAVING 
        total_paid > 250
),
student_course_avg AS (
    SELECT 
        s.student_id,
        DATE_FORMAT(p.payment_date, '%Y-%m') AS payment_month,
        AVG(c.price) AS avg_course_price
    FROM 
        students s
    JOIN enrollments e ON s.student_id = e.student_id
    JOIN payments p ON e.enrollment_id = p.enrollment_id
    JOIN courses c ON e.course_id = c.course_id
    GROUP BY 
        s.student_id, payment_month
)
SELECT 
    sp.payment_month,
    sp.student_name,
    sp.total_paid,
    sc.avg_course_price
FROM 
    student_monthly_payments sp
JOIN 
    student_course_avg sc 
    ON sp.student_id = sc.student_id AND sp.payment_month = sc.payment_month
ORDER BY 
    sp.payment_month, sp.student_name;


-- List the top 3 highest paying students (by total amount paid). Show their name, total payment, and number of courses.

SELECT S.name, SUM(P.amount_paid) AS TotalAmount,
COUNT(c.course_name) AS NoOfCourse
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
GROUP BY S.name
ORDER BY SUM(P.amount_paid) DESC
LIMIT 3;


-- Find courses where more than 50% of enrolled students paid using ‘Credit Card’.

SELECT 
    c.course_name,
    COUNT(DISTINCT CASE WHEN p.payment_method = 'Credit Card' THEN e.student_id END) AS credit_card_users,
    COUNT(DISTINCT e.student_id) AS total_enrolled
FROM 
    courses c
JOIN enrollments e ON c.course_id = e.course_id
JOIN payments p ON e.enrollment_id = p.enrollment_id
GROUP BY 
    c.course_id, c.course_name
HAVING 
    COUNT(DISTINCT CASE WHEN p.payment_method = 'Credit Card' THEN e.student_id END) > 
    0.5 * COUNT(DISTINCT e.student_id);


-- List students who paid for a course using more than one method (e.g., first PayPal, then UPI).

SELECT 
    s.name AS student_name,
    COUNT(DISTINCT p.payment_method) AS payment_methods_used,
    GROUP_CONCAT(DISTINCT p.payment_method ORDER BY p.payment_method SEPARATOR ', ') AS payment_methods
FROM 
    students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN payments p ON e.enrollment_id = p.enrollment_id
GROUP BY 
    s.student_id, s.name
HAVING 
    COUNT(DISTINCT p.payment_method) > 1;


-- Find the earliest payment date for each student and the course it was for.

WITH Earliest AS(
SELECT S.name, C.course_name, P.payment_date, ROW_NUMBER() 
OVER(PARTITION BY S.name ORDER BY P.payment_date) AS EarliestPayment
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id)
SELECT name, course_name, payment_date
FROM Earliest
WHERE EarliestPayment=1;


/* For each course category, show:
total revenue,
number of enrollments,
average course price. */

SELECT c.category, SUM(p.amount_paid) AS TotalRevenue, 
COUNT(e.enrollment_id) AS NumberOfEnrollments, ROUND(AVG(c.price), 2) AS AverageCoursePrice
FROM 
    courses c
JOIN enrollments e ON e.course_id = c.course_id
JOIN payments p ON e.enrollment_id = p.enrollment_id
GROUP BY c.category;


-- Find the course with the highest revenue per student (i.e., total revenue divided by number of unique students).

SELECT C.course_name, SUM(P.amount_paid)/ COUNT(E.student_id) AS HighestRevenue
FROM 
    courses c
JOIN enrollments e ON e.course_id = c.course_id
JOIN payments p ON e.enrollment_id = p.enrollment_id
GROUP BY C.course_name
ORDER BY SUM(P.amount_paid)/ COUNT(E.student_id) DESC
LIMIT 1; 


-- List students who enrolled in a course but paid less than the course price.

SELECT S.name, C.price, P.amount_paid
FROM students S
JOIN enrollments E ON S.student_id= E.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN payments P ON P.enrollment_id= E.enrollment_id
WHERE price> amount_paid;


-- END