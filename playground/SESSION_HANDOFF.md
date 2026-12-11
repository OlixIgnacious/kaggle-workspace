# Session handoff: ML interview prep with Kaggle Playground data

Last updated 2026-12-11. Paste or point a new Claude session at this file to continue.
The bigger roadmap and question list is in [ml_interview_roadmap.md](ml_interview_roadmap.md).

---

## 1. Goal and how to teach

- **Goal:** learn ML concepts well enough to explain them out loud in interviews. Kaggle Playground data is only practice material. No leaderboard work (no submissions, no stacking).
- **One step at a time.** Give a small experiment, let the user run it and paste the output, then discuss.
- **Ask for a guess before they run it**, and ask for answers in their own words. Each topic ends with an interview question.
- **Explain every new function or concept the first time it appears:** what it does, when to use it, how to use it. The user asked for this explicitly ("always").
- **Plain words, tied to lines that are in their code.** Side derivations (for example the gradient-descent "multiplier" explanation) confused them. If maths is needed, say it is not part of their code.
- **Run code before giving it** when possible, and say honestly whether it was run. Do not reveal results before they guess.
- Mini-batch / stochastic gradient descent was deferred. Come back to it under neural network basics.
- Do not add Claude/Anthropic attribution to commits or PRs (global rule in the user's CLAUDE.md).

---

## 2. Environment

- Project root: `.../Workspace/kaggle` (a git repo; `playground/s4e10/` was untracked, check `.gitignore` excludes the CSVs before adding).
- Python: `.venv` in the project root, managed with `uv`. scikit-learn 1.9.1, xgboost and lightgbm are installed (the user ran them).
- Notebook kernels start in the notebook's own folder, so inside `playground/s4e10/` load data with `data/train.csv`, not `playground/s4e10/data/train.csv` (the user hit this `FileNotFoundError` on 2026-12-11).
- scikit-learn 1.9 metric functions return plain Python floats: write `round(accuracy_score(...), 4)`, not `accuracy_score(...).round(4)` (that raises `AttributeError`). Cells 1 to 3 in section 4 were dry-run against the real data on 2026-12-11 and pass.
- Data:
  - `playground/s4e5/data/{train,test}.csv`: flood probability, regression, 1.1M rows.
  - `playground/s4e10/data/{train,test}.csv`: loan default, binary, 58,645 train rows, 14.24% default.
- Notebooks:
  - `playground/s4e5/s4e5.ipynb`: linear regression, gradient descent, Ridge, Lasso, cross-validation, GridSearchCV.
  - `playground/s4e10/s4e10.ipynb`: logistic regression, trees, bagging, forest, boosting, XGBoost, LightGBM, feature importance.
  - `playground/s4e10/metrics_imbalance.ipynb`: **new, just created, only an empty cell so far.**
- Notes already written: `playground/s4e5/linearreg.md`, `playground/s4e10/logit_learning_notes.md`.

---

## 3. What is done

| Topic | Notebook | Key result |
|---|---|---|
| Gradient descent (batch) | s4e5 | `lr=0.1` converged to the same R² as `LinearRegression` (0.845); `0.001` too slow; `1.1` diverged |
| Gradient descent for logistic regression | s4e10 (given, user may not have run it) | loss 0.693 to 0.240, AUC 0.905, same as `sm.Logit` |
| Underfitting and overfitting | s4e5, s4e10 | tree depth: train R² rises, test R² peaks then falls; more data shrinks the gap |
| Regularization | s4e5 | 500 rows, 230 polynomial features: no regularization test R² 0.69; Ridge `alpha=100` about 0.84; Lasso `alpha=0.001` keeps 82 of 230 features, test 0.82 |
| Cross-validation, hyperparameters | s4e5 | CV picked `alpha=300`, test R² 0.838; wider grid showed degree 1 ties degree 2, so pick the simpler model |
| Decision trees | s4e10 | best depth 10, test AUC 0.912; unlimited depth overfits (train 1.0, test 0.83) |
| Bagging (by hand and `BaggingClassifier`) | s4e10 | 50 deep trees: AUC 0.939; bagging does not help stable models (logit unchanged) |
| Random forest | s4e10 | default `max_features='sqrt'` 0.933 at 50 trees; tuned `max_features=0.5`: 0.940 |
| Boosting | s4e10 | `lr=0.1` peaks near 1,000 to 1,500 trees (test AUC 0.959), then overfits; `lr=0.01` needs many more trees; early stopping stopped at 433 trees |
| XGBoost, LightGBM | s4e10 | test AUC 0.957 and 0.957, same as sklearn boosting, just faster (binning, multi-core) |
| Feature selection | s4e10 | impurity vs permutation importance disagree on continuous features; dropping 5 of 22 features kept test AUC (0.9453 to 0.9462) |

Lessons to keep repeating:
- Never judge a model by its train score; never tune on the test set.
- A grid search only finds the best of what you tried.
- If two scores differ by less than the CV std, they are tied; pick the simpler model.
- Feature importance is a hint, not proof: correlated features hide each other (Lasso kept pair terms, `loan_amnt` looked useless because `loan_percent_income` covers it).
- Keep or drop a whole categorical feature, not single dummy columns.

---

## 4. Where we stopped

Topic: **metrics and imbalanced data** (Priority 1 interview topic), in `playground/s4e10/metrics_imbalance.ipynb`.

The user has not yet pasted the output of cells 1 to 3 below. **Do not reveal the baseline numbers before they guess.**

**Cell 1: load and encode**
```python
import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split

df = pd.read_csv('data/train.csv')
y = df['loan_status']
X = df.drop(columns=['id', 'loan_status'])
X = pd.get_dummies(X, columns=X.select_dtypes(exclude='number').columns, drop_first=True)

print(y.value_counts(normalize=True))
```

**Cell 2: stratified split**
```python
X_tr, X_te, y_tr, y_te = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y)

print("train default rate:", y_tr.mean().round(4))
print("test default rate: ", y_te.mean().round(4))
```

**Cell 3: the useless baseline (predict "no default" for everyone)**
```python
from sklearn.metrics import accuracy_score, recall_score, precision_score

pred_all_zero = np.zeros(len(y_te), dtype=int)

print("accuracy: ", round(accuracy_score(y_te, pred_all_zero), 4))
print("recall:   ", recall_score(y_te, pred_all_zero))
print("precision:", precision_score(y_te, pred_all_zero, zero_division=0))
```

Questions asked: guess the accuracy and recall first; what does this say about using accuracy here?

---

## 5. Planned sections for `metrics_imbalance.ipynb`

| # | Section | You will learn |
|---|---|---|
| 1 | Stratified split | why a split must keep the default rate in both parts (done above) |
| 2 | The useless baseline | high accuracy, zero recall (cell 3 above) |
| 3 | Confusion matrix by hand | TP, FP, FN, TN counted without sklearn |
| 4 | Precision, recall, F1 | by hand, then checked with sklearn |
| 5 | Threshold sweep | how the cut-off trades precision for recall |
| 6 | ROC-AUC vs PR-AUC | why PR-AUC (`average_precision_score`) is more honest on imbalanced data |
| 7 | Cost-based threshold | choose a cut-off from the cost of a missed default |
| 8 | Fixing imbalance | `class_weight='balanced'`, resampling; what each really changes (AUC is unaffected by weights; calibration is) |
| 9 | Calibration | calibration curve, Brier score; does "30%" mean 30%? |
| 10 | Mock interview round | questions asked, answers written by the user |

Models to compare across metrics: logistic regression (AUC about 0.905), random forest (about 0.945), gradient boosting (about 0.957).

After this: repeat on a second dataset (S4E7 insurance cross-sell, about 12% positive, from memory; download with `kagglehub.competition_download('playground-series-s4e7', output_dir='data')`).

---

## 6. Remaining topics (see roadmap section 7 for questions)

1. Metrics and imbalanced data (in progress), calibration.
2. Data leakage and bias-variance.
3. Categorical encoding and missing values (S4E8 mushrooms is a good dataset).
4. k-NN, PCA, k-means.
5. Neural network basics, including mini-batch gradient descent.
6. Mock interview rounds.
7. Later: refine the older notebooks (clip the age and employment-length outliers of 123 in S4E10, drop `id` in S4E5, add log features, interaction terms).

---

## 7. Open interview questions the user has not yet answered

- Why does boosting overfit with more trees when a forest does not? (They gave a partial answer; a model answer was provided.)
- When would you trust Lasso, impurity importance, or permutation importance? (Said "not sure"; a model answer was provided. Worth asking again later in their own words.)
- XGBoost/LightGBM speed vs accuracy (answered: "binning, same model").

---

## 8. How to resume

Tell the new session: "Read `playground/SESSION_HANDOFF.md` and continue with the metrics and imbalanced data notebook." Then paste the output of cells 1 to 3 from `metrics_imbalance.ipynb`.
