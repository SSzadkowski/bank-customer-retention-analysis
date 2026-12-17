# Bank Customer Retention Analysis

An end-to-end analysis of customer churn using SQL, Python, machine learning, SHAP, and Tableau. The project explores which customer groups are more likely to leave and how a risk score can help a retention team prioritize follow-up.

## Project Overview

Customer churn matters to banks because losing a customer can reduce long-term relationships and product use. This project examines a historical customer snapshot, identifies patterns linked with `Exited`, builds a churn classification model, and presents customer risk in Tableau. The analysis can help teams focus retention reviews, but it does not estimate proven financial impact or show that a particular offer will prevent churn.

## Project Objectives

- Understand observed churn patterns.
- Identify customer segments with higher churn rates.
- Find the features that contribute most to model predictions.
- Build and evaluate a model that ranks customers by churn risk.
- Explain overall and individual predictions.
- Turn the findings into practical retention review priorities.

## Tools and Technologies

- SQLite and SQL
- Python, Pandas, NumPy
- Matplotlib and Seaborn
- Scikit-learn and Optuna
- SHAP
- Jupyter Notebook
- Tableau

## Project Structure

```text
Bank_Churn/
├── bank_churn.db
├── data/
│   ├── Churn_Modelling.csv
│   └── processed/
│       ├── bank_customers_enriched.csv
│       ├── ml_split/
│       │   ├── train_set.csv
│       │   └── test_set.csv
│       ├── model_outputs/
│       │   ├── model_curves.csv
│       │   ├── test_predictions_evaluated.csv
│       │   └── test_predictions_with_shap.csv
│       └── optuna_results/
│           ├── hist_gradient_boosting_trials.csv
│           ├── mlp_neural_network_trials.csv
│           └── random_forest_trials.csv
├── Python/
│   ├── models/
│   │   └── final_hgb_pipeline.joblib
│   ├── notebooks/
│   │   ├── 01_exploratory_data_analysis.ipynb
│   │   ├── 02_ml_data_preparation.ipynb
│   │   ├── 03_churn_modeling.ipynb
│   │   ├── 04_model_evaluation.ipynb
│   │   └── 05_model_explainability_shap.ipynb
│   ├
│   └── requirements.txt
├── sql/
│   ├── 01_data_quality_checks.sql
│   ├── 02_data_preparation.sql
│   └── 03_business_analysis.sql
└── Tableau/
    ├── Actionable Watchlist.png
    ├── Bank_Customer_Retention_Executive_Dashboard.twbx
    ├── Customer Segmentation.png
    └── Executive Overview.png
```

## Data Overview

The main dataset contains 10,000 customer records and 17 columns. `Exited` is the target: `1` means the customer left and `0` means the customer stayed. There are 2,037 churned customers (20.37%) and 7,963 retained customers (79.63%). Customer attributes include age, geography, gender, credit score, tenure, balance, product count, card ownership, activity status, and estimated salary.

The dataset used in this project is Churn_Modelling.csv, published on Kaggle by Aakash50897.

The project includes the original CSV file and a SQLite database created for data preparation and analysis. The SQL quality-check script checks row and identifier counts, nulls, blank strings, binary values, category values, numeric ranges, balance storage types, and row-number uniqueness. Python preparation reports no missing values in the selected model features.

The enriched SQL view adds age, balance, and activity segments. The balance cutoffs are project-defined quartile thresholds, not official bank tiers.

## SQL Analysis

### Data Quality Checks

`01_data_quality_checks.sql` checks the customer table for its size, duplicate or missing IDs, nulls, blank category strings, unexpected binary values, category counts, numeric ranges, balance storage types, older-age records, and row-number completeness. These checks are designed to surface data issues before analysis. The script does not make changes to the source table.

### Data Preparation

`02_data_preparation.sql` previews age groups, quartiles among customers with positive balances, and activity status. It creates `customers_enriched` with the original customer attributes plus `AgeGroup`, `BalanceSegment`, and `ActivityStatus`. Its balance segments use the documented cutoffs: Low at or below 100,169.51, Medium below 139,529.93, and VIP at or above 139,529.93; zero balance is its own group.

### Business Analysis

`03_business_analysis.sql` summarizes overall churn and compares churn by age, balance segment, activity, products, and geography. Results from the dataset show:

- Customers aged 45–59 had the highest churn rate at 49.45% (897 of 1,814). Customers under 30 had the lowest rate at 7.56%.
- Germany had a 32.44% churn rate (814 of 2,509), compared with 16.15% in France and 16.67% in Spain.
- Inactive customers churned at 26.85%, versus 14.27% among active customers. Inactive customers represented 63.92% of all churners.
- Customers with one product churned at 27.71% and accounted for 1,409 churners (69.17% of all churn). The three- and four-product groups had higher rates, but contained only 266 and 60 customers.
- The Medium balance segment had a churn rate of 26.35% and held the largest share of churners (41.29%). Balance held by churned customers is not the same as lost revenue.

These are observed differences in a static dataset and should not be read as causal effects.

## Python Analysis and Machine Learning

### Exploratory Data Analysis

`01_exploratory_data_analysis.ipynb` reviews distributions, descriptive statistics, churn balance, and churn patterns by age, balance segment, activity, geography, and product count. The analysis also compares age and balance by churn status and checks simple correlations. The clearest descriptive patterns are the higher churn among 45–59-year-olds, German customers, inactive customers, and customers with one product.

### Machine Learning Data Preparation

`02_ml_data_preparation.ipynb` selects 10 predictors: credit score, geography, gender, age, tenure, balance, number of products, card ownership, activity status, and estimated salary. Customer identifiers, surname, row number, and precomputed segments are not used as predictors. The data is split into 8,000 training and 2,000 test customers with similar churn shares. Numeric values are scaled, categorical fields are one-hot encoded, and binary fields are passed through. Preprocessing is fitted on training data before it is applied to test data.

### Churn Modeling

`03_churn_modeling.ipynb` compares five baseline algorithms, then tunes Random Forest, HistGradientBoosting, and an MLP using random search and Optuna. Five-fold cross-validation and five-seed stability checks are used during model development. HistGradientBoosting was selected because it had the highest mean validation Average Precision across the seed checks (0.6940, standard deviation 0.0027) and a strong tuned validation score. The final test set remains separate from this model selection process.

### Model Evaluation

`04_model_evaluation.ipynb` evaluates the selected model on the 2,000-customer test set using threshold 0.35. It reports the confusion matrix, ROC curve, precision–recall curve, risk tiers, and a comparison with the default 0.50 threshold. At 0.35, more churners are identified, at the cost of flagging more retained customers. The right threshold depends on outreach capacity and the relative costs of missed churn and unnecessary contact.

### Model Explainability

`05_model_explainability_shap.ipynb` calculates global and individual SHAP explanations and saves customer-level drivers for Tableau. `NumOfProducts` is the largest aggregated contributor to predictions (39.70% of mean absolute SHAP contribution), followed by `Age` (22.94%) and `IsActiveMember` (11.99%). The notebook includes feature dependence plots and true-positive, false-negative, and false-positive case studies. It also runs a counterfactual What-If analysis that changes the product count in hypothetical inputs. SHAP describes model behavior; the counterfactual scenarios do not prove that a real intervention will change churn.

## Machine Learning Results

The final model is `HistGradientBoosting` with a classification threshold of `0.35`.

| Metric | Test result |
|---|---:|
| Average Precision | 0.7504 |
| ROC-AUC | 0.8869 |
| Precision | 0.6870 |
| Recall | 0.6634 |
| F1-score | 0.6750 |
| F2-score | 0.6680 |

On the test set, the model correctly flagged 270 of 407 churners. It also flagged 123 customers who stayed and missed 137 customers who churned. At the selected threshold, 393 customers were flagged for review.

## Tableau Dashboards

The packaged workbook is [`Tableau/Bank_Customer_Retention_Executive_Dashboard.twbx`](Tableau/Bank_Customer_Retention_Executive_Dashboard.twbx). The project includes these screenshots:

### Executive Overview

![Executive Overview dashboard](Tableau/executive_overview.png)

### Customer Segmentation

![Customer Segmentation dashboard](Tableau/customer_segmentation.png)

### Actionable Watchlist

![Actionable Watchlist dashboard](Tableau/actionable_watchlist.png)

The workbook supports review of overall churn, customer segments, and a customer watchlist. Risk tiers use Low below 0.20, Moderate from 0.20 to below 0.35, High from 0.35 to below 0.60, and Critical at or above 0.60. The watchlist includes filters for risk tier, geography, recommended action, and CustomerId search.

Any `Saved Revenue`, `Net Retention Profit`, or What-If scenario outputs in the dashboard are estimates based on assumptions. They are not observed business outcomes. Counterfactual model predictions are decision-support scenarios and do not establish that an action will prevent a customer from leaving. Explore the live, interactive dashboard on **[Tableau Public](https://public.tableau.com/app/profile/szymon.szadkowski5973/viz/Bank_Customer_Retention_Executive_Dashboard/ExecutiveOverview)**.

## Key Business Insights

- Age and geography show substantial differences in observed churn: customers aged 45–59 and customers in Germany have the highest rates among the reported segments.
- Inactivity is associated with a notably higher churn rate and accounts for nearly two-thirds of churners.
- Customers with one product account for most churners by count. Very high rates in the three- and four-product groups come from small samples and need cautious interpretation.
- The model’s most influential features are product count, age, and activity status. These help explain predictions but do not identify causes.
- The 0.35 threshold flags about one in five test customers and catches roughly two-thirds of test churners, providing a concrete starting point for a retention review queue.

## Limitations and Future Improvements

The data is a static historical snapshot without a documented time window. Results may not transfer to a different customer base or future period. Model probabilities are estimates, and the threshold reflects a chosen trade-off rather than a universal optimum. The balance and financial scenario calculations depend on assumptions, and the What-If analysis is not causal evidence.

Possible next steps include validating the model on newer time-based data, monitoring performance after deployment, testing threshold choices against real outreach capacity and offer costs, confirming the source and definitions of the data, and measuring retention outcomes through a controlled experiment.

## Conclusion

The project connects SQL profiling and segmentation with Python exploration, churn modeling, SHAP explanations, and Tableau reporting. Together, these steps describe where churn is concentrated, estimate which customers may need review, and make the model’s signals easier to inspect. The outputs can support retention planning while leaving final decisions and impact measurement to the business.
