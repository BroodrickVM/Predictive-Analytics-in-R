# Insurance Claim Occurrence Prediction in R

## Overview
This project builds a machine learning workflow in **R** to predict whether a policyholder will have a **claim occurrence** using the dataset in `AllCover.xlsx`.

The analysis includes:
- loading and inspecting the dataset
- cleaning and converting variables to the correct data types
- splitting the data into training and testing sets
- fitting a **Random Forest** classification model
- evaluating model performance using a confusion matrix, accuracy, ROC curve, and AUC
- identifying important predictors using variable importance plots

## Dataset
The dataset is stored in:

`AllCover.xlsx`

Sheet used:

`Sheet2`

### Variables
The dataset contains the following fields:
- `YEAR`
- `AGERANGE`
- `GENDER`
- `TOL`
- `EPI`
- `EXPOSURE`
- `TP`
- `EC`
- `COST`
- `NOC`
- `NOLC`
- `Claim_Occurence`

### Target Variable
- `Claim_Occurence`
  - `C` = Claim occurred
  - `NC` = No claim occurred

## Requirements
Install the required R packages before running the script.

```r
install.packages("readxl")
install.packages("dplyr")
install.packages("randomForest")
install.packages("pROC")
install.packages("ggplot2")
```

Load the libraries:

```r
library(readxl)
library(dplyr)
library(randomForest)
library(pROC)
library(ggplot2)
```

## Project Workflow

### 1. Load the data
```r
Comprehensive <- read_excel("C:/Users/velap/OneDrive/Desktop/AllCover.xlsx", sheet = "Sheet2")
```

### 2. Convert variable types
```r
Comprehensive <- Comprehensive %>%
  mutate(
    YEAR = as.numeric(YEAR),
    AGERANGE = as.factor(AGERANGE),
    GENDER = as.factor(GENDER),
    TOL = as.factor(TOL),
    Claim_Occurence = as.factor(Claim_Occurence)
  )
```

### 3. Split the data
```r
set.seed(123)
index <- sample(2, nrow(Comprehensive), replace = TRUE, prob = c(0.7, 0.3))

Training <- Comprehensive[index == 1, ]
Testing  <- Comprehensive[index == 2, ]
```

### 4. Train the Random Forest model
```r
RFM <- randomForest(
  Claim_Occurence ~ .,
  data = Training,
  ntree = 500,
  importance = TRUE
)
```

### 5. Make predictions
```r
pred_class <- predict(RFM, newdata = Testing)
```

### 6. Evaluate the model
```r
CFM <- table(Actual = Testing$Claim_Occurence, Predicted = pred_class)
accuracy <- sum(diag(CFM)) / sum(CFM)
```

### 7. ROC and AUC
```r
prob_pred <- predict(RFM, newdata = Testing, type = "prob")[, "C"]
roc_obj <- roc(Testing$Claim_Occurence, prob_pred, levels = c("NC", "C"))
auc(roc_obj)
```

## Expected Outputs
Running the script should produce:
- a summary of the dataset structure
- a train/test split of the observations
- a fitted Random Forest classification model
- a confusion matrix
- classification accuracy
- a ROC curve
- an AUC score
- a variable importance plot

## Common Errors and Fixes

### 1. `could not find function "read_excel"`
This means `readxl` has not been loaded.

**Fix:**
```r
library(readxl)
```

### 2. `there is no package called 'randomForest'`
This means the package is not installed.

**Fix:**
```r
install.packages("randomForest")
library(randomForest)
```

### 3. `unexpected end of input`
This usually happens when the `install.packages(...)` command is incomplete.

**Correct example:**
```r
install.packages(c("readxl", "dplyr", "randomForest", "pROC", "ggplot2"))
```

### 4. Restarting R session after package installation
After R restarts, load the libraries again before running the rest of the script.

## Notes
- Do not include `install.packages(...)` inside the main analysis script every time you run it.
- Install packages once, then keep only the `library(...)` lines in your working script.
- Use exact column names from the Excel sheet, especially `Claim_Occurence`.
- The workbook must remain in the same file path unless you update the path in the script.

## Suggested File Structure
```text
project-folder/
│-- AllCover.xlsx
│-- claim_occurrence_model.R
│-- README.md
```

## Author
Velaphi Mudziki

## License
This project is for academic and research purposes.

