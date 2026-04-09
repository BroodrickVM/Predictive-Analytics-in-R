# Install packages once if needed
install.packages("randomForest")
library(readxl)
library(dplyr)
library(randomForest)
library(pROC)
library(ggplot2)

# 1. Load data
Comprehensive <- read_excel("C:/Users/velap/OneDrive/Desktop/AllCover.xlsx", sheet = "Sheet2")

# 2. Inspect data
str(Comprehensive)
summary(Comprehensive)
sum(is.na(Comprehensive))

# 3. Convert variables to correct types
Comprehensive <- Comprehensive %>%
  mutate(
    YEAR = as.numeric(YEAR),
    AGERANGE = as.factor(AGERANGE),
    GENDER = as.factor(GENDER),
    TOL = as.factor(TOL),
    Claim_Occurence = as.factor(Claim_Occurence)
  )

# Optional: check levels of target
levels(Comprehensive$Claim_Occurence)

# 4. Correlation for numeric variables only
num_vars <- Comprehensive %>%
  select(EPI, EXPOSURE, TP, EC, COST, NOC, NOLC)

cor_matrix <- cor(num_vars, use = "complete.obs")
print(cor_matrix)

# 5. Train-test split
set.seed(123)
index <- sample(2, nrow(Comprehensive), replace = TRUE, prob = c(0.7, 0.3))

Training <- Comprehensive[index == 1, ]
Testing  <- Comprehensive[index == 2, ]

# 6. Build Random Forest model
RFM <- randomForest(
  Claim_Occurence ~ YEAR + AGERANGE + GENDER + TOL + EPI + EXPOSURE + TP + EC + COST + NOC + NOLC,
  data = Training,
  importance = TRUE,
  ntree = 500
)

# 7. Predictions
Claim_Occurence_Pred <- predict(RFM, newdata = Testing)

# Add predictions to testing set
Testing$Claim_Occurence_Pred <- Claim_Occurence_Pred

# 8. Confusion matrix
CFM <- table(Actual = Testing$Claim_Occurence, Predicted = Testing$Claim_Occurence_Pred)
print(CFM)

# 9. Classification accuracy
Classification_Accuracy <- sum(diag(CFM)) / sum(CFM)
Misclassification_Rate <- 1 - Classification_Accuracy

print(Classification_Accuracy)
print(Misclassification_Rate)

# 10. Model summary and plot
print(RFM)
plot(RFM)

# 11. Variable importance
varImpPlot(RFM)

# 12. ROC curve and AUC
# Need predicted probabilities for positive class
prob_pred <- predict(RFM, newdata = Testing, type = "prob")[, "C"]

# Make sure response is coded with correct positive class
roc_obj <- roc(response = Testing$Claim_Occurence, predictor = prob_pred, levels = c("NC", "C"))

plot(roc_obj, main = "ROC Curve")
abline(a = 0, b = 1, lty = 2)

auc_value <- auc(roc_obj)
print(auc_value)

# 13. Final comparison table
final_data <- data.frame(
  Actual = Testing$Claim_Occurence,
  Predicted = Testing$Claim_Occurence_Pred
)

head(final_data)
View(final_data)

