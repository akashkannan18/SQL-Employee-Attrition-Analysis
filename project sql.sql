create database workforce;
use workforce;
show tables;

alter table managers
rename column `ï»¿ManagerID` to managerID;

alter table departments
rename column `ï»¿DepartmentID` to DepartmentID;

alter table skills
rename column `ï»¿SkillID` to SkillID;

alter table designations
rename column ï»¿DesignationID to DesignationID;

alter table locations
rename column ï»¿LocationID to LocationId;

desc employees;

-- employee status check
select
`Employment Status`,
count(*) as total_employees
from employees
group by `Employment Status`;

--  department Wise Headcount
select
d.DepartmentName,
count(e.EmployeeID) as total_employees
from employees e
join departments d
on	e.DepartmentID = d.DepartmentID
group by d.DepartmentName
order by total_employees desc;

-- employees attrition rate
select
count(*) as total_employees,
sum(`Employment Status` in ('Resigned','Terminated')) as total_exits,
round(sum(`Employment Status` in ('Resigned','Terminated')) * 100 / count(*), 2) as attrition_rate
from employees;

-- Department-wise Attrition Analysis
select
d.DepartmentName,
count(e.EmployeeID) as total_employees,
sum(e.`Employment Status` in ('Resigned','Terminated')) as total_exits
from employees e
join departments d
on e.DepartmentID = d.DepartmentID
group by d.DepartmentName
order by total_exits desc;

-- Department-wise Attrition rate (%)

select
d.DepartmentName,
round(sum(e.`Employment Status` in ('Resigned','Terminated')) * 100 / count(*), 2) as attrition_rate
from employees e
join departments d
on e.DepartmentID = d.DepartmentID
group by d.DepartmentName
order by attrition_rate desc;

-- Top 5 Attrition Hotspots (above 20%)
select
d.DepartmentName,
round(sum(e.`Employment Status` in ('Resigned','Terminated')) * 100 / count(*), 2) as attrition_rate
from employees e
join departments d
on e.DepartmentID = d.DepartmentID
group by d.DepartmentName
having attrition_rate > 20
order by attrition_rate desc
limit 5;

desc employees;

-- Employee Tenure :
select EmployeeID, `Date of Joining`, `Date of Exit`,
`Employment Status`
from employees
limit 5;

-- Tenure using DATEDIFF :
select EmployeeID,
datediff(coalesce(`Date of Exit`,curdate()),`Date of Joining`) as tenure_days
from employees;

-- Employee Tenure Calculation (DATEDIFF) :
select EmployeeID, `Employment Status`,
datediff(
coalesce(nullif(`Date of Exit`,''),curdate()),
`Date of Joining`
) as tenure_days
from employees;

-- Monthly Hiring Count :
select date_format(`Date of Joining`,'%Y-%m') as hire_month,
count(*) as total_hires
from employees
group by hire_month
order by hire_month;

-- Upcoming Work Anniversaries (Next 30 Days)
select EmployeeID, `Date of Joining`
from employees
where date_add(
`Date of Joining`,
interval timestampdiff(year,`Date of Joining`,curdate()) year
) between curdate() and date_add(curdate(),interval 30 day);

-- Early Exits (Within 12 Months) :
select EmployeeID, `Date of Joining`, `Date of Exit`
from employees
where `Employment Status` in ('Resigned','Terminated')
and timestampdiff(month,`Date of Joining`,`Date of Exit`) < 12;

desc employees;

alter table employees
rename column `Monthly Salary (â‚¹)` to `Monthly_Salary`;

-- Annual Salary Calculation:
select EmployeeID,
`Monthly_Salary` * 12 as annual_salary
from employees;

-- Salary Bands – ₹10,000
select EmployeeID,
Monthly_Salary,
round(Monthly_Salary/10000)*10000 as round_band,
ceil(Monthly_Salary/10000)*10000 as ceil_band,
floor(Monthly_Salary/10000)*10000 as floor_band,
mod(Monthly_Salary,10000) as remainder
from employees;

-- Increment Planning using Performance Rating
select EmployeeID, Monthly_Salary, `Performance Rating`,
case
when `Performance Rating` >= 4 then Monthly_Salary * 1.15
when `Performance Rating` = 3 then Monthly_Salary * 1.10
else Monthly_Salary * 1.05
end as new_salary
from employees;

-- Payroll Audit Sample
select EmployeeID, Monthly_Salary
from employees
where mod(EmployeeID,10) = 0;select EmployeeID, Monthly_Salary
from employees
where mod(cast(right(EmployeeID,4) as unsigned),10) = 0;

-- Salary Leaderboard – Top 25 employees
select EmployeeID, Monthly_Salary
from employees
order by Monthly_Salary desc
limit 25 offset 0;

desc skills;
desc employeeskills;

-- Department-wise Skills Matrix 
select d.DepartmentName, s.SkillName,
count(distinct es.EmployeeID) as total
from departments d
cross join skills s
left join employees e on e.DepartmentID = d.DepartmentID
left join employeeskills es
on es.EmployeeID = e.EmployeeID
and es.SkillID = s.SkillID
group by d.DepartmentName, s.SkillName;

-- List Missing Skills 
select s.SkillName
from skills s
left join employeeskills es on es.SkillID = s.SkillID
where es.SkillID is null;

desc departments;
desc designations;
desc locations;
desc managers;
desc employees;
select e.EmployeeID, e.`Full Name`,
d.DepartmentName, ds.DesignationName,
l.LocationName, m.ManagerCode,
count(distinct es.SkillID) as skills,
e.`Monthly_Salary`
from employees e
left join departments d on e.DepartmentID=d.DepartmentID
left join designations ds on e.DesignationID=ds.DesignationID
left join locations l on e.LocationID=l.LocationID
left join managers m on e.ManagerID=m.ManagerID
left join employeeskills es on e.EmployeeID=es.EmployeeID
where e.`Employment Status`='Active'
and e.`Performance Rating`>=4
group by e.EmployeeID, e.`Full Name`,
d.DepartmentName, ds.DesignationName,
l.LocationName, m.ManagerCode, e.`Monthly_Salary`;

desc employees;

-- desc employees:
select
EmployeeID,
`Full Name`,
'High Rating, Low Hike' as reason
from employees
where `Performance Rating` >= 4
and `Last Hike (%)` < 5;

-- Tenure between 1 and 2 years :
select
EmployeeID,
`Full Name`,
'Tenure 1-2 Years' as reason
from employees
where timestampdiff(
year,
`Date of Joining`,
coalesce(`Date of Exit`,curdate())
) between 1 and 2;

-- Low-rated employees :
select
EmployeeID,
`Full Name`,
'Low Performance Rating' as reason
from employees
where `Performance Rating` <= 2;

select EmployeeID, `Full Name`, 'High Rating'
from employees
where `Performance Rating` >= 4 and `Last Hike (%)` < 5

union

select EmployeeID, `Full Name`, 'Tenure 1-2 Years'
from employees
where timestampdiff(year, `Date of Joining`, curdate()) between 1 and 2

union

select EmployeeID, `Full Name`, 'Low Rating'
from employees
where `Performance Rating` <= 2;

-- Pay Inversion :
select
a.EmployeeID, a.`Full Name`,
b.EmployeeID, b.`Full Name`
from employees a
join employees b
on a.DesignationID = b.DesignationID
and a.`Date of Joining` < b.`Date of Joining`
and a.`Monthly_Salary` < b.`Monthly_Salary`;

-- Same-day Joiners :
select
a.EmployeeID, a.`Full Name`,
b.EmployeeID, b.`Full Name`,
a.`Date of Joining`
from employees a
join employees b
on a.DepartmentID = b.DepartmentID
and a.`Date of Joining` = b.`Date of Joining`
and a.EmployeeID < b.EmployeeID;

-- company avarage salary :
select EmployeeID, `Full Name`,
`Monthly_Salary`,
(select avg(`Monthly_Salary`) from employees) as avg_salary
from employees
where `Monthly_Salary` > (
select avg(`Monthly_Salary`) from employees
);

-- Employees Earning More Than All Support Employees :
select EmployeeID, `Full Name`, `Monthly_Salary`
from employees
where `Monthly_Salary` > ALL (
    select e.`Monthly_Salary`
    from employees e
    join departments d
    on e.DepartmentID = d.DepartmentID
    where trim(d.DepartmentName) = 'Support'
);

-- Department-wise Salary Comparison :
select EmployeeID, `Full Name`, DepartmentID,
`Monthly_Salary`,
(select avg(e2.`Monthly_Salary`)
from employees e2
where e2.DepartmentID = e.DepartmentID) as dept_avg
from employees e;

-- Department-wise Salary Percentage Difference :
select e.EmployeeID, e.`Full Name`, e.`Monthly_Salary`,
d.avg_salary,
round((e.`Monthly_Salary`-d.avg_salary)/d.avg_salary*100,2) as percentage_difference
from employees e
join (select DepartmentID, avg(`Monthly_Salary`) avg_salary
from employees group by DepartmentID) d
on e.DepartmentID=d.DepartmentID
order by percentage_difference desc;

-- Employees Earning More Than Their Department Average Salary :
select EmployeeID, `Full Name`, `Monthly_Salary`
from employees e
where `Monthly_Salary` > (
select avg(`Monthly_Salary`)
from employees
where DepartmentID = e.DepartmentID
);

-- Employees Having Both Python and SQL Skills :
select e.EmployeeID, e.`Full Name`
from employees e
where exists (
select 1 from employeeskills es
join skills s on es.SkillID = s.SkillID
where es.EmployeeID = e.EmployeeID
and s.SkillName = 'Python'
)
and exists (
select 1 from employeeskills es
join skills s on es.SkillID = s.SkillID
where es.EmployeeID = e.EmployeeID
and s.SkillName = 'SQL'
);

-- Employees Without Testing Skill :
select e.EmployeeID, e.`Full Name`
from employees e
where not exists (
select 1
from employeeskills es
join skills s on es.SkillID = s.SkillID
where es.EmployeeID = e.EmployeeID
and s.SkillName = 'Testing'
);

-- Employee Salary Ranking by Designation :
select
EmployeeID,
`Full Name`,
DesignationID,
Monthly_Salary as monthly_salary,
row_number() over(partition by DesignationID order by Monthly_Salary desc) as row_num,
rank() over(partition by DesignationID order by Monthly_Salary desc) as salary_rank,
dense_rank() over(partition by DesignationID order by Monthly_Salary desc) as dense_salary_rank
from employees;

-- Top 3 Employees in Each Designation :
with designation_ranks as (
select
EmployeeID,
`Full Name`,
DesignationID,
Monthly_Salary as monthly_salary,
dense_rank() over(partition by DesignationID order by Monthly_Salary desc) as salary_rank
from employees
)
select *
from designation_ranks
where salary_rank <= 3
order by DesignationID, salary_rank;

-- Salary Quartiles by Department 
select
EmployeeID,
`Full Name`,
DepartmentID,
Monthly_Salary as monthly_salary,
ntile(4) over(partition by DepartmentID order by Monthly_Salary) as salary_quartile
from employees;

-- Percent Rank by Department :
select
EmployeeID,
`Full Name`,
DepartmentID,
Monthly_Salary as monthly_salary,
round(percent_rank() over(partition by DepartmentID order by Monthly_Salary), 4) as salary_percent_rank
from employees;

-- Monthly Hiring Analysis :
with monthly_hires as (
select
date_format(`Date of Joining`, '%Y-%m-01') as hire_month,
count(*) as hires
from employees
group by date_format(`Date of Joining`, '%Y-%m-01')
)
select
hire_month,
hires,
lag(hires) over(order by hire_month) as previous_month,
lead(hires) over(order by hire_month) as next_month,
first_value(hires) over(order by hire_month) as first_month,
last_value(hires) over(
order by hire_month
rows between unbounded preceding and unbounded following
) as last_month
from monthly_hires;

-- Running Total & 3-Month Moving Average :
with monthly_hires as (
select
date_format(`Date of Joining`, '%Y-%m-01') as hire_month,
count(*) as hires
from employees
group by date_format(`Date of Joining`, '%Y-%m-01')
)
select
hire_month,
hires,
sum(hires) over(order by hire_month) as running_total,
round(avg(hires) over(
order by hire_month
rows between 2 preceding and current row
), 2) as moving_avg_3_month
from monthly_hires;

-- Department-wise Attrition Scorecard :
with dept_count as (
    select
        DepartmentID,
        count(*) as total_employees,
        sum(`Employment Status` = 'Resigned') as total_exits
    from employees
    group by DepartmentID
),
attrition as (
    select *,
        round(total_exits / total_employees * 100, 2) as attrition_percentage
    from dept_count
),
dept_rank as (
    select *,
        dense_rank() over(order by attrition_percentage desc) as dept_rank
    from attrition
)
select *
from dept_rank
order by dept_rank;

--  Monthly Hiring Calendar
with recursive months as (
    select date('2017-01-01') as month_date

    union all

    select date_add(month_date, interval 1 month)
    from months
    where month_date < '2026-12-01'
)
select
    date_format(m.month_date, '%Y-%m') as hiring_month,
    count(e.EmployeeID) as total_hires
from months m
left join employees e
on date_format(e.`Date of Joining`, '%Y-%m') =
   date_format(m.month_date, '%Y-%m')
group by m.month_date
order by m.month_date;

-- Career Path using Recursive CTE :
create table career_path (
    designation varchar(100),
    next_designation varchar(100)
);

insert into career_path values
('Software Engineer', 'Senior Software Engineer'),
('Senior Software Engineer', 'Technical Lead'),
('Technical Lead', 'Engineering Manager');

with recursive career as (
    select designation, next_designation, 1 as level
    from career_path
    where designation = 'Software Engineer'

    union all

    select c.designation, cp.next_designation, c.level + 1
    from career c
    join career_path cp
    on c.next_designation = cp.designation
)
select * from career;

-- HR Reporting: Views & Temporary Tables :

-- Employee Details View
create or replace view vw_employee_details as
select
    e.EmployeeID,
    e.`Full Name`,
    d.DepartmentName,
    dg.DesignationName,
    l.LocationName,
    e.`Employment Status`,
    e.`Performance Rating`,
    e.Monthly_Salary
from employees e
left join departments d
on e.DepartmentID = d.DepartmentID
left join designations dg
on e.DesignationID = dg.DesignationID
left join locations l
on e.LocationID = l.LocationID;
select * from vw_employee_details
limit 10;

-- Department Attrition View
create or replace view vw_department_attrition as
select
    e.DepartmentID,
    d.DepartmentName,
    count(*) as headcount,
    sum(e.`Employment Status` = 'Resigned') as exits,
    round(sum(e.`Employment Status` = 'Resigned')
    / count(*) * 100, 2) as attrition_percentage
from employees e
left join departments d
on e.DepartmentID = d.DepartmentID
group by e.DepartmentID, d.DepartmentName;

select *
from vw_department_attrition
order by attrition_percentage desc;

-- Subquery Reporting
select *
from (
    select
        DepartmentID,
        count(*) as headcount,
        sum(`Employment Status` = 'Resigned') as exits
    from employees
    group by DepartmentID
) as dept_summary;

-- CTE Reporting :
with dept_summary as (
    select
        DepartmentID,
        count(*) as headcount,
        sum(`Employment Status` = 'Resigned') as exits
    from employees
    group by DepartmentID
)
select *
from dept_summary;

-- Temporary Table :
create temporary table tmp_department_summary as
select
    DepartmentID,
    count(*) as headcount,
    sum(`Employment Status` = 'Resigned') as exits
from employees
group by DepartmentID;
select * from tmp_department_summary;

-- EXPLAIN Query Plan :	
explain
select * from tmp_department_summary;

-- Department Summary Stored Procedure :
drop procedure if exists sp_department_summary;
delimiter //

create procedure sp_department_summary(
    in p_department_name varchar(50),
    out p_headcount int,
    out p_average_salary decimal(12,2)
)
begin
    select
        count(*),
        round(avg(e.Monthly_Salary), 2)
    into p_headcount, p_average_salary
    from employees e
    join departments d
    on e.DepartmentID = d.DepartmentID
    where d.DepartmentName = p_department_name;
end //

delimiter ;







