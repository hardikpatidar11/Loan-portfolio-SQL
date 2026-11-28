

# Where do loans go bad? A SQL analysis of a bank loan portfolio

An analysis of a synthetic retail loan portfolio (4,303 loans) in MySQL. The dataset was built for practice and is not real bank data.

## Questions answered
- Overall NPA rate and loan status mix
- NPA rate by product, employment type, branch and quarter
- Which branch and product combinations carry the most risk
- How much money is stuck in NPA loans

## Key findings
- 246 of 4,303 loans are NPAs (5.72%)
- Business loans have the highest NPA rate at 13.85%
- Loans given in Q2-Q3 2024 went bad at about 14.2% vs about 4.4% in other quarters
- Jaipur business loans stand out at 33.3% (20 of 60 loans)

## Files
- loan_analysis.sql: all queries with results and findings
- loan_portfolio_full_analysis.pdf: the full written analysis

## Tools
MySQL, joins, CTEs, CASE-based percentages, cohort analysis
