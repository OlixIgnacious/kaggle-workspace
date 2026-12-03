# Logistic regression on S4E10: findings and what to learn next

This is a review of `s4e10.ipynb`. It covers what the notebook already does well, what the data says about the model, and an ordered list of topics to learn next. The numbers come from the notebook outputs and from extra checks run on `data/train.csv`.

---

## 1. What you have already covered

| Topic | Where in the notebook |
|---|---|
| One-hot encoding with `drop_first`, aligning test columns to train | cells 11–12 |
| Fitting `sm.Logit` and reading the summary (coef, z, p, CI, pseudo-R², LLR) | cells 15–17 |
| Odds ratios with 95% CIs | cell 21 |
| Confusion matrix and precision/recall at threshold 0.5 | cells 22–23 |
| ROC curve and AUC | cell 27 |
| Choosing a threshold with Youden's J (0.196 → recall 0.80) | cell 29 |
| Gain and lift tables and charts | cells 32–34 |

That is a solid core. Everything below builds on it.

---

## 2. What the data says about the current model

### 2.1 The model underfits; it does not overfit
- Train AUC is **0.901** and validation AUC is **0.905**. Validation is no worse than train, so variance (overfitting) is not the problem. Bias is: a straight line in log-odds is too simple for this data.
- Strong gradient-boosted models on this competition usually reach about 0.95–0.96 AUC. Most of that gap comes from **non-linear effects and interactions**, which plain logit cannot represent unless you build them by hand (see §3.3).

### 2.2 Some effects are strongly non-linear
Default rate by decile of `loan_percent_income`:

```
≤0.06  0.063 | 0.06–0.08 0.067 | ... | 0.20–0.23 0.126 | 0.23–0.29 0.161 | >0.29  0.616
```

The default rate barely moves for 90% of the range, then jumps to **62%** in the top decile. One linear coefficient (14.4) cannot capture a jump like that.

`person_income` behaves similarly: default rate falls from 34% in the lowest decile to 4% in the highest, and the curve looks more like a function of **log(income)** than of raw income.

`loan_grade` also has a jump: A/B/C default at 5–14%, then D–G default at 59–82%. That is why B and C are not significant while D–G each have an odds ratio of about 9–16.

### 2.3 Collinearity hides real effects
- `cb_person_default_on_file` matters a lot on its own (default rate 11.5% for N vs **29.9%** for Y), yet its p-value in the model is 0.72. The reason: **every** grade A and B loan has `N`, and grades C–G are about 50/50. The grade already carries that information, so the flag adds almost nothing once grade is in the model. This is a classic example of how a p-value describes a variable's contribution *given the other variables*, not how important the variable is.
- `person_age` and `cb_person_cred_hist_length` have a correlation of **0.87**. Both come out insignificant (p ≈ 0.57 and 0.66) because each one masks the other.
- `loan_int_rate` has a VIF of **10.8**, because the interest rate is set by the grade (mean rate climbs 7.3 → 20.3 from A to G).
- `loan_percent_income` is essentially `loan_amnt / person_income` (correlation 0.97). That explains the **negative** coefficient on `loan_amnt`: holding the income ratio fixed, a larger loan implies a higher income. Don't read that sign as "bigger loans are safer".

### 2.4 Coefficients depend on units
- The odds ratio of 1.8 million for `loan_percent_income` is correct, but it is per +1.0, which means the loan grows by 100% of income. Per +0.10 the odds ratio is `exp(1.44) ≈ 4.2`, which is easier to interpret.
- `person_income` shows an OR of `1.0000` because it is per $1. Per $10k it is `exp(-0.052) ≈ 0.95`.
- Fix: standardize the numeric features, or rescale them to meaningful units, before comparing coefficients.

### 2.5 Data quality
- `person_age` max is **123**, and `person_emp_length` max is **123**. 28 rows have an employment length longer than `age − 14`. These are data errors; cap or clip them.
- `person_home_ownership = OTHER` has only **89** rows, which is why its CI is so wide (OR 1.3–5.9).
- The default rate is **14.2%**, so the classes are imbalanced (see §3.6).

### 2.6 Process gaps
- There is a single 80/20 split, so the AUC estimate comes from one random draw. Use **stratified k-fold CV**.
- There is no `submission.csv` yet. Predict on `encoded_test_df` and write `id, loan_status` (a probability) in the format of `sample_submission.csv`.
- Minor: `X_train` was cast to float *after* fitting. Cast before `sm.Logit(...)` to keep bool dtypes away from statsmodels.

---

## 3. What to learn next (in order)

### 3.1 Theory you should be able to explain
- **The logit link**: `log(p/(1−p)) = β₀ + β·x`. Coefficients are additive in log-odds and multiplicative in odds, and they are *not* linear in probability.
- **Maximum likelihood**: what "Current function value: 0.239" means (the average negative log-likelihood, i.e. log loss), and why the optimizer is Newton–Raphson/IRLS.
- **Log loss vs AUC**: AUC only measures how well the model ranks loans. Log loss also measures whether the probabilities are correct. Kaggle scores this competition on AUC; a business pricing a loan needs good log loss.
- **Gini = 2·AUC − 1**. This is the standard metric in credit scoring. Your model's Gini is **0.81**.

### 3.2 Inference and model diagnostics (statsmodels)
- **VIF** (`statsmodels.stats.outliers_influence.variance_inflation_factor`) to detect collinearity (§2.3).
- **Likelihood-ratio tests** to compare nested models, for example "does dropping `person_age` + `cb_person_cred_hist_length` hurt?" (`2·(LL_full − LL_reduced) ~ χ²`).
- **Joint Wald tests** for categorical groups: `logit_model.wald_test('loan_grade_B = loan_grade_C = 0')`. It tests whether a whole group of dummies matters, not each dummy on its own.
- **AIC/BIC** for model selection.
- **Average marginal effects**: `logit_model.get_margeff().summary()`. Each effect reads as "+1 unit of x changes P(default) by Δ percentage points", which is easier to explain than odds ratios.
- **Robust standard errors**: `fit(cov_type='HC1')`.
- **Complete or quasi-complete separation**: what happens when a feature perfectly predicts the outcome. Coefficients blow up, which is one reason regularization exists.

### 3.3 Feature engineering for a linear model
This is the biggest lever for closing the AUC gap.
- **Log transforms**: `log(person_income)` and `log(loan_amnt)`.
- **Binning plus dummies** for threshold effects, e.g. `loan_percent_income > 0.3`, or grade grouped into {A–C, D–G}.
- **Splines**: `patsy`/`statsmodels` formulas with `bs(x, df=4)`, or `sklearn.preprocessing.SplineTransformer`. They let logit fit curves.
- **Interactions**: e.g. `loan_grade × loan_percent_income`, `home_ownership × loan_intent`. In statsmodels formulas: `smf.logit('loan_status ~ C(loan_grade) * loan_percent_income + ...', data=df)`.
- **Ordinal encoding** for `loan_grade` (A=1 … G=7) as an alternative to 6 dummies.
- **Weight of Evidence (WoE) and Information Value (IV)**: the classic credit-scorecard method. Bin each feature, replace each bin with `ln(%good / %bad)`, then fit logit on the WoE values. It handles non-linearity and makes coefficients interpretable. IV ranks how predictive each feature is.
- **Credit scorecard scaling**: convert log-odds into points (e.g. "+20 points doubles the odds"). This is how banks deploy logit in practice.

### 3.4 Regularization and the scikit-learn workflow
- `sklearn.linear_model.LogisticRegression` with **L2 (ridge)**, **L1 (lasso, does feature selection)** and **elastic-net**. Tune `C` with `LogisticRegressionCV`.
- Regularization **requires scaled features** (`StandardScaler`).
- A `Pipeline` + `ColumnTransformer` (`OneHotEncoder(handle_unknown='ignore')` + `StandardScaler`) replaces the manual `get_dummies`/`reindex` and prevents leakage when you cross-validate.
- **`StratifiedKFold` cross-validation** (5 folds) with `cross_val_score(..., scoring='roc_auc')` instead of a single split.
- statsmodels is for *inference* (p-values, CIs). scikit-learn is for *prediction* (pipelines, CV, regularization). Learn when to use each.

### 3.5 Probability calibration
- **Calibration curve** (`sklearn.calibration.CalibrationDisplay`): are loans predicted at 20% default actually defaulting 20% of the time?
- **Brier score**, and the **Hosmer–Lemeshow** test (the classic goodness-of-fit test for logit).
- Unregularized logit is usually well calibrated. Class weighting (below) breaks calibration, so check it.

### 3.6 Class imbalance and cost-based thresholds
- `class_weight='balanced'` vs. leaving the data as is and moving the threshold (which you already do with Youden). Know that these two are largely equivalent for ranking, and that **AUC is unaffected by either**.
- **Cost-based threshold**: choose the threshold that minimizes `cost_FN × FN + cost_FP × FP`. A missed default costs far more than a rejected good loan. This is more realistic than Youden's J.
- **Precision–recall curve and average precision**: more informative than ROC when positives are rare.
- **KS statistic**: the maximum gap between the cumulative distributions of goods and bads. It is standard in credit risk and is closely related to Youden's J.

### 3.7 Explaining the model
- Coefficient plots with CIs, after standardizing features.
- **Partial dependence** plots to see the fitted shape after adding splines.
- **SHAP** (`shap.LinearExplainer`) for per-loan explanations. Regulators often require these for credit decisions ("adverse action reasons").

### 3.8 Moving beyond logit (for the competition score)
- **Gradient boosting**: LightGBM, XGBoost and CatBoost. They capture the jumps and interactions automatically and should reach about 0.95+ AUC here.
- Use logit as a **baseline**, and as a **stacking meta-model** over boosted models' out-of-fold predictions.
- **The original dataset**: Playground datasets are synthetic, generated from a real one (for S4E10, the "Credit Risk Dataset"). Adding the original rows to training is a common Playground technique.
- **Adversarial validation**: check whether train and test come from the same distribution. Your `describe()` outputs suggest they do.

---

## 4. Suggested next notebook cells (short checklist)

1. Clip `person_age` to ≤ 80 and `person_emp_length` to ≤ `person_age − 14`.
2. Add `log_income`, `log_loan_amnt`, and `pct_income_gt_0_3`; drop `cb_person_cred_hist_length` (or `person_age`) and compare AIC with an LR test.
3. Print VIFs before and after.
4. Refit with a formula that includes `C(loan_grade) * loan_percent_income`. Compare validation AUC with 0.905.
5. Move to an sklearn `Pipeline` + `LogisticRegressionCV` with 5-fold stratified CV.
6. Plot a calibration curve and compute the Brier score.
7. Write `submission.csv` and submit to get a public leaderboard baseline.
8. Train LightGBM on the same folds and compare it with logit.

---

## 5. Useful references
- *An Introduction to Statistical Learning* (James et al.), ch. 4 (free PDF): logistic regression basics.
- *Applied Logistic Regression* (Hosmer, Lemeshow, Sturdivant): diagnostics, goodness of fit, interactions.
- Naeem Siddiqi, *Credit Risk Scorecards*: WoE/IV binning and scorecard scaling.
- statsmodels docs: `Logit`, `get_margeff`, `wald_test`, formula API (`statsmodels.formula.api.logit`).
- scikit-learn user guide: "Linear Models → Logistic regression", "Probability calibration", "Tuning the decision threshold".
