# zippto-night-owl-data-analysis
Data-driven analysis of Zippto's night-time orders, customer behavior, unit economics, and free-delivery experiment to identify profitability opportunities and support business decisions.

## Project Overview

This project analyzes Zippto's night-time food delivery operations to understand customer behavior, order patterns, and profitability.

The analysis focuses on identifying whether late-night orders create business value or lead to financial losses. It also evaluates the impact of a free-delivery experiment on customer ordering behavior and contribution margin.

## Business Objectives

- Analyze night-time and daytime order performance.
- Evaluate city-wise revenue and contribution margins.
- Understand customer repeat ordering behavior.
- Compare delivery performance and refund rates.
- Evaluate the free-delivery experiment.
- Provide data-driven recommendations for business decisions.

## Tools and Technologies

- Python
- Pandas
- NumPy
- SQL
- DuckDB
- Matplotlib
- Google Colab

## Project Workflow

1. Data loading and exploration.
2. Data cleaning and preprocessing.
3. Timezone standardization to IST.
4. City name standardization.
5. Duplicate and test-order removal.
6. Exploratory data analysis.
7. Unit economics and contribution margin analysis.
8. Free-delivery experiment evaluation.
9. SQL analysis of 12 business questions.

## Key Findings

- Total cleaned delivered orders: 316,981.
- Night orders since launch: 29,343.
- Night order share since launch: 16.89%.
- Night average order value: ₹475.08.
- Day average order value: ₹575.30.
- Night on-time delivery rate: 80.31%.
- Day on-time delivery rate: 66.58%.
- Night contribution margin per order: -₹22.78.
- Day contribution margin per order: ₹97.17.
- Night repeat customer rate: 85.72%.
- Hyderabad has the lowest night contribution margin per order at -₹53.96.

## Free-Delivery Experiment

The free-delivery group recorded 14.85% more night orders per assigned user compared with the control group.

However, free delivery reduced contribution before store costs per order:

- Control: ₹61.99
- Free delivery: ₹37.26

This indicates that higher order frequency does not necessarily translate into higher profitability.

## Business Recommendation

Zippto should avoid offering free delivery across all night-time orders without further evaluation.

Instead, the company should focus on improving city-level night economics, optimizing operating costs, and testing targeted promotions that increase customer activity while protecting contribution margins.

## Repository Files

- `Zippto_Night_Owl_Analysis.ipynb` – Python data cleaning, analysis, and experiment evaluation.
- `analysis.sql` – SQL solutions for all 12 business questions.

## Conclusion

The analysis highlights an important business opportunity: night-time customers show strong repeat behavior, but night operations currently have negative contribution margins. Improving unit economics while retaining loyal customers should be the primary focus.
