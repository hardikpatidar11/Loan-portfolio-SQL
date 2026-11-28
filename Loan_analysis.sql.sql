
-- question What is the distribution of loans across different loan statuses?
SELECT
    loan_status,
    COUNT(*) AS total_loans
FROM loans
GROUP BY loan_status;

-- answer The dataset contains 3,344 Active loans, 713 Closed loans,
--  and 246 NPA loans. Active loans form the largest category, while NPA loans account for approximately 5.72% of the total loan portfolio, 
-- indicating the proportion of loans classified as non-performing.


-- question What is the overall NPA percentage of the loan portfolio?

with npa_number as (
 select count(*)as npa_count from loans 
where loan_status ='npa'
)
,
total_count as (
 select count(*) as total_loans from loans
 )
,
percentage_of_npa as (
 select (npa_count/total_loans)*100
as npa_percentage
 from npa_number, total_count
 )
 select * from percentage_of_npa;
 
-- answerThe overall NPA rate is 5.72%,
--  meaning approximately 5.72 out of every 100 loans in the portfolio are classified as Non-Performing Assets.


 -- question Which loan product contributes the highest percentage of total NPA loans?
 
 
 with total_count_of_npa as 
 ( select count(*) as npa_count from loans
 where loan_status ='npa'
 ),
product_count as ( select product_id,count(*)  as product_count
from loans
where loan_status = 'npa'
group by product_id)
select product_id, product_count/npa_count * 100 as highest_percentage_of_bad_loans 
from product_count,total_count_of_npa
order by highest_percentage_of_bad_loans desc limit 1;

-- answer Product ID 4 contributes the highest share of total NPA loans, accounting for approximately 36.99% of all NPA cases.
-- analysis This indicates that more than one-third of the total NPA loans are concentrated in a single loan product, 
-- highlighting a significant concentration of credit risk.



-- question Which loan product has the highest NPA rate?


SELECT p.product_name,
       COUNT(*) AS total_loans,
       SUM(CASE WHEN l.loan_status = 'NPA' THEN 1 ELSE 0 END) AS npa_loans,
       ROUND(100 * SUM(CASE WHEN l.loan_status = 'NPA' THEN 1 ELSE 0 END) / COUNT(*), 2) AS npa_rate_pct
FROM loans l
JOIN loan_products p ON l.product_id = p.product_id
GROUP BY p.product_name
ORDER BY npa_rate_pct DESC;


-- answer Business Loans have the highest NPA rate at 13.85%, 
-- followed by Personal Loans at 6.62% and Education Loans at 5.34%. Gold Loans have the lowest NPA rate at 1.65%. 
-- This indicates that Business Loans carry the highest credit-risk exposure among the loan products analysed.




-- which Branch has the highest npa percentage

with npa_percentage as ( 
select 
branch_id, 
count(*) as total_npa from loans 
where loan_status = 'npa'
group by branch_id) 
,
total_loans as ( 
select branch_id,
count(*) as loans_total
from loans
group by branch_id
 )
,
branch_npa_percentage as ( 
select t.branch_id,
coalesce( n.total_npa,0) as total_npa,
t.loans_total,
coalesce(n.total_npa,0)*100.0/t.loans_total as npa_percentage
from total_loans t
left join npa_percentage n
on t.branch_id=n.branch_id
)
select * from branch_npa_percentage
order by npa_percentage desc 
limit 1;

-- answer Branch ID 7 has the highest NPA percentage at 9.00%, 
-- with 37 NPA loans out of 411 total loans.
--  This indicates that approximately 9 out of every 100 loans in this branch are classified as NPAs, 
-- highlighting a potential area of concern for credit-risk management.



-- How much money is stuck in NPA loans, by product? 

with Stuck_in_npa as (
select 
p.product_name,round(sum(l.outstanding_principal),2) as Total_npa_loans_INR 
from loans l
join  loan_products p on p.product_id = l.product_id
where l.loan_status = 'npa'
group by p.product_name

) 
select * from stuck_in_npa;

-- ANSWER Business Loans have the highest outstanding NPA amount at ₹10.47 crore, followed by Home Loans at ₹6.92 crore and Education Loans at ₹2.11 crore. 
-- This indicates that Business and Home Loans account for a significant portion of the money stuck in NPA accounts.

-- how many customers we have in each city? 

select count(*)as number_of_people,
 trim(city) from customers 
group by trim(city)
order by count(*) desc;

-- answer Pune has the highest customer base with 488 customers, followed by Indore (442) and Delhi (424). Kolkata has the lowest customer base with 69 customers,
--  indicating that the customer distribution is concentrated more heavily in Pune, Indore and Delhi



-- how many customers we have in each employement_type?
select count(*) as number_of_people,employment_type
from customers 
group by employment_type
order by count(*) desc;

-- answer  Salaried customers form the largest segment with 910 customers,
 -- followed by Self-Employed customers (554) and Business Owners. This indicates that the customer base is predominantly salaried.



-- NPA % Per employment_type

with total_npa as ( 
select c.employment_type,
count(*) as npa_total
from loans l 
join customers c on c.customer_id=l.customer_id
where l.loan_status='npa'
group by c.employment_type
),
total_per_employment_type as 
( select c.employment_type,
count(*) as total_per_employment_type
from loans l 
join customers c on c.customer_id=l.customer_id
group by c.employment_type
)
select e.employment_type,
 round((n.npa_total/e.total_per_employment_type)*100,2)as npa_percentage
from total_npa n 
join total_per_employment_type e on e.employment_type=n.employment_type;

-- ANSWER: Business Owner has the highest NPA rate at 11%, then Salaried at 3.86%, and Self-Employed is the lowest at 6.65%.
-- MEANING: Business Owners have approximately 2.85 times the NPA rate of Salaried borrowers, 
-- indicating a higher concentration of loan defaults among this employment category.

-- Which branch and product combination is worst?

select b.branch_name,
p.product_name,
count(*)as npa_loans
from loans l 
join branches b on l.branch_id=b.branch_id
join loan_products p on p.product_id=l.product_id
where l.loan_status='npa'
group by b.branch_name,p.product_name
order by npa_loans desc
limit 15;

-- explanation: The analysis identifies the top 15 branch and product combinations with the highest number of NPA loans.
			 -- Jaipur Malviya Nagar – Business Loan recorded the highest number of NPAs, with 20 cases, followed by Delhi
	         --  Nehru Place – Personal Loan with 14 cases. This highlights potential credit-risk concentration in these	
             -- branch-product combinations and helps identify areas requiring further investigation.
-- Extra customer profile

With total_people as (
select count(distinct (c.customer_id)) as total_people 
from customers c
join loans l on l.customer_id=c.customer_id
where l.loan_status ='npa'
),
gender_wise_total as ( 
select c.gender,count(distinct (c.customer_id))as male_or_female
from customers c
join loans l on l.customer_id=c.customer_id
where l.loan_status = 'npa'
group by gender
)
 select g.gender,
 round((g.male_or_female/t.total_people*100),2) as percentage_of_total
 from gender_wise_total g ,total_people t;


-- answer The percentage of male who is defaulting on loans are 61.23%, and for female it is 38.77%


-- The 10 customers with the most money outstanding.
with outstanding_principal_total as 
( 
select c.full_name,
round(sum(l.outstanding_principal),0) as total_outstanding 
from loans l 
join customers c on c.customer_id=l.customer_id
group by c.full_name,c.customer_id
)
select * from outstanding_principal_total
order by total_outstanding desc
limit 10;


-- RESULT: Through this querry we got know about top 10 customers whose total amount is outstanding the highest



-- NPA % by year and quarter




SELECT
YEAR(disbursal_date) AS year,
QUARTER(disbursal_date) AS quarter,
COUNT(CASE WHEN loan_status = 'npa' THEN 1 END) AS npa_loans,
COUNT(*) AS total_loans,
ROUND(
COUNT(CASE WHEN loan_status = 'npa' THEN 1 END)
* 100.0 / COUNT(*), 2
) AS npa_percentage
FROM loans
GROUP BY
YEAR(disbursal_date),
QUARTER(disbursal_date)
ORDER BY
year,
quarter;

-- RESULT: Loans given in Q2-Q3 2024 have an NPA rate of about 14.2% against about 4.4% for other quarters, with Q3 2024 the worst at 17.67%.
-- MEANING: (one sentence on what could cause one period to go bad, for example weaker approvals that period)
-- CAVEAT: recent quarters look low only because those loans are still young.

-- Which branch and product combination is worst?

select b.branch_name,
p.product_name,
count(case when l.loan_status='npa' then 1 end)
 as npa_loans, 
 count(*) as total_loans,
 round(count(case when loan_status='npa' then 1 end)*100/
 count(*),2) as npa_percentage
 from loans l 
join branches b on b.branch_id=l.branch_id
join loan_products p on p.product_id=l.product_id
group by b.branch_name,
p.product_name
having count(*)>=30
order by npa_percentage desc;

-- RESULT: Jaipur business loans have an NPA rate of 33.3% (20 of 60 loans), about 2.6x the ~12.8% for business loans at the other branches shown. Jaipur's other products are in line with other branches.
-- MEANING: (one sentence, for example that the risk sits in one product at one branch, so the fix is a review of Jaipur's business-loan approvals and not the whole branch)
-- CAVEAT: pairs with fewer than 30 loans are excluded; Bhopal business (49 loans) is a second area to watch.