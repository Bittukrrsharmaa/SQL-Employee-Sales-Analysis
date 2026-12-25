
CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    emp_id INT,
    sale_date DATE,
    product VARCHAR(50),
    sales_amount NUMERIC(12,2)
);

INSERT INTO sales VALUES
(101, 1, '2026-01-01', 'Laptop', 50000),
(102, 1, '2026-01-05', 'Mobile', 30000),
(103, 2, '2026-01-03', 'Laptop', 40000),
(104, 3, '2026-01-04', 'Mobile', 40000),
(105, 4, '2026-01-06', 'Tablet', 20000),
(106, 5, '2026-01-02', 'Laptop', 35000),
(107, 6, '2026-01-07', 'Mobile', 25000),
(108, 7, '2026-01-08', 'Tablet', 25000),
(109, 9, '2026-01-03', 'Laptop', 60000),
(110, 10, '2026-01-05', 'Mobile', 45000),
(111, 11, '2026-01-09', 'Tablet', 30000),
(112, 12, '2026-01-10', 'Laptop', 20000),
(113, 13, '2026-01-04', 'Laptop', 70000),
(114, 14, '2026-01-06', 'Mobile', 50000),
(115, 15, '2026-01-11', 'Tablet', 50000);



CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    department VARCHAR(50),
    city VARCHAR(50),
    salary INT,
    joining_date DATE
);

INSERT INTO employees VALUES
(1, 'Rahul', 'IT', 'Delhi', 90000, '2022-01-10'),
(2, 'Amit', 'IT', 'Mumbai', 80000, '2022-03-15'),
(3, 'Priya', 'IT', 'Delhi', 80000, '2023-01-20'),
(4, 'Rohit', 'IT', 'Jaipur', 70000, '2023-06-10'),
(5, 'Neha', 'HR', 'Delhi', 75000, '2022-02-12'),
(6, 'Karan', 'HR', 'Mumbai', 65000, '2023-04-18'),
(7, 'Simran', 'HR', 'Jaipur', 65000, '2023-07-22'),
(8, 'Mohit', 'HR', 'Delhi', 50000, '2024-01-05'),
(9, 'Ankit', 'Sales', 'Mumbai', 85000, '2022-05-10'),
(10, 'Pooja', 'Sales', 'Delhi', 75000, '2023-02-14'),
(11, 'Vikas', 'Sales', 'Jaipur', 70000, '2023-08-19'),
(12, 'Sneha', 'Sales', 'Mumbai', 60000, '2024-02-01'),
(13, 'Arjun', 'Finance', 'Delhi', 95000, '2021-11-15'),
(14, 'Kavita', 'Finance', 'Mumbai', 85000, '2022-09-10'),
(15, 'Manish', 'Finance', 'Jaipur', 85000, '2023-03-12');



select * from employees;

select * from sales



-- . Real-world project questions


-- Level 1 – Basic SQL
-- Easy
-- 1. Rank all employees based on salary.
select emp_id,emp_name,salary,
rank() over (order by salary desc)
from employees

-- 2. Give department-wise salary ranking.
select department,emp_name,salary,
dense_rank() over(order by salary desc)
from employees
-- 3. Find the highest-paid employee in each department.

select *
from(
select emp_id, emp_name, salary,
dense_rank() over (partition by department order by salary desc ) as ranking
from employees 
) t
where ranking = 1

-- 4. Find the second-highest salary in each department.
select * from (
select emp_name, department, salary,
dense_rank() over (partition by department order by salary desc ) as ranking
from employees
)t
where ranking = 2
order by department

-- 5. Find the top 3 highest-paid employees in the company.
select * from(
select emp_name,department,salary,
dense_rank() over(order by salary desc) as ranking
from employees
) t
where ranking in (1,2,3)
order by salary desc

-- Level 2 – Intermediate
-- Medium
-- 6. Find the top 2 distinct salaries in every department.
select * from (
select emp_name, department, salary,
dense_rank() over (partition by department order by salary desc) as ranking 
from employees 
)t
where ranking <=2
order by department,salary desc 
-- 7. Find employees sharing the same salary rank.
select * from(
select emp_name , department, salary,
rank() over (partition by department order by salary desc) as ranking
from employees
) t
where ranking > 2
order by department, ranking
-- 8. Find the third-highest-paid employee in every department.
select * 
from (
select emp_name,department,salary,
dense_rank() over (partition by department order by salary desc) as ranking
from employees
)t
where ranking = 3
order by salary desc;
-- 9. Give employees unique row numbers department-wise, ordered by salary.
select * ,
row_number() over (partition by department order by salary desc) as ranking
from employees
-- 10. Find the newest employee in each department using ROW_NUMBER().
select * from(
select emp_name,department ,joining_date,
row_number() over (partition by department order by joining_date desc) as joining
from employees
)t
where joining = 1

-- Level 3 – Real-world Business Analysis
-- Advanced
-- 11. Find the top 3 sales employees in each department.
with employees_sales AS(
    select e.emp_id,
    e.emp_name,
    e.department,
    sum(s.sales_amount) as sales_amount
    from  employees e
    join sales s
    on e.emp_id = s.emp_id

    group by  e.emp_id,
    e.emp_name,
    e.department
),

sales_ranking as (
select emp_name,department,sales_amount,
dense_rank() OVER(PARTITION BY department ORDER BY sales_amount desc) as salling
from employees_sales
)
select * from
sales_ranking
where salling <=3
order by salling
-- 12. Rank employees by total sales amount.
with total_amount as (
select e.emp_name,e.department,sum(s.sales_amount) as total_amount
from employees e
join sales s
on e.emp_id = s.emp_id
group by e.emp_name,e.department
),
ranking as(
select emp_name,department,total_amount,
dense_rank() over(partition by department order by total_amount desc) as rankiing
from total_amount
)
select * from ranking

-- 13. Find the highest-revenue product in each department.
with product_revenue as (
select 
e.department,
e.emp_name,
sum(s.sales_amount) as total_revenue
from employees e
join sales s
on e.emp_id = s.emp_id
group by e.department,e.emp_name
),
product_higest as (
select emp_name,department,total_revenue,
dense_rank() over (partition by department order by total_revenue) as ranking
from product_revenue
)
select * from product_higest
where ranking = 1
order by department

-- 14. Find the employee with the second-highest total sales in each department.
with saless as (
select 
e.emp_name,
e.department,
sum(s.sales_amount) as total_sales

from employees e
join sales s
on e.emp_id = s.emp_id
group by e.emp_name,e.department
),
product_second as (
select emp_name,department,
dense_rank() over (partition by department order by total_sales desc) as ranking
from saless
)
select * from product_second
where ranking = 2
order by department

-- 15. Identify departments where multiple employees share the highest salary.
with ranked_salry as (
select emp_id, emp_name,department,salary,
dense_rank() over(partition by department order by salary desc) as ranking
from employees
),
top_salary as (select * from ranked_salry where ranking = 1) 
select 
department,
emp_name,
salary
from top_salary
where department IN (
    SELECT department
    FROM top_salary
    GROUP BY department
    HAVING COUNT(*) > 1
)
ORDER BY department, emp_name;

select * from employees
-- Level 4 – Interview & Management Tasks
-- Hard
-- 16. Find the top 2 employees by sales in each city.
WITH city_sales AS (
    SELECT
        e.emp_id,
        e.emp_name,
        e.city,
        SUM(s.sales_amount) AS total_sales
    FROM employees e
    JOIN sales s
        ON e.emp_id = s.emp_id
    GROUP BY
        e.emp_id,
        e.emp_name,
        e.city
),

sales_ranking AS (
    SELECT
        emp_name,
        city,
        total_sales,
        DENSE_RANK() OVER (
            PARTITION BY city
            ORDER BY total_sales DESC
        ) AS ranking
    FROM city_sales
)

SELECT *
FROM sales_ranking
WHERE ranking <= 2
ORDER BY city, ranking;
-- 17. Find each employee's sales rank within their department.
WITH employee_sales AS (
    SELECT
        e.emp_id,
        e.emp_name,
        e.department,
        SUM(s.sales_amount) AS total_sales
    FROM employees e
    JOIN sales s
        ON e.emp_id = s.emp_id
    GROUP BY
        e.emp_id,
        e.emp_name,
        e.department
),

sales_ranking AS (
    SELECT
        emp_name,
        department,
        total_sales,
        DENSE_RANK() OVER (
            PARTITION BY department
            ORDER BY total_sales DESC
        ) AS sales_rank
    FROM employee_sales
)

SELECT *
FROM sales_ranking
ORDER BY department, sales_rank;
-- 18. Find the highest-paid employee who joined most recently in each department.
with employess_ranking as (
select emp_name,department,joining_date,salary,
row_number() over (partition by department order by joining_date desc ,salary desc ) as ranking
from employees
)

select emp_name, department, salary , joining_date
from employess_ranking
where ranking = 1
order by department

-- 19. Find the top 20% employees by salary in each department.
with ranking as(
select emp_name,department,salary,
ntile (5) over(partition by department order by salary desc) salary_increase
from employees
)
select *  from ranking 
where salary_increase = 1
order by department

-- 20. Create a department-wise employee salary leaderboard.

SELECT
    emp_id,
    emp_name,
    department,
    city,
    salary,

    DENSE_RANK() OVER (
        PARTITION BY department
        ORDER BY salary DESC
    ) AS salary_rank,

    ROW_NUMBER() OVER (
        PARTITION BY department
        ORDER BY salary DESC, emp_id
    ) AS leaderboard_position

FROM employees
ORDER BY department, leaderboard_position;