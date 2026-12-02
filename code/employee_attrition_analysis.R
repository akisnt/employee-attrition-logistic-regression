# Run this script from the project root folder (the one containing code/, data/, report/),
# e.g. open the folder as an RStudio project or set it with Session > Set Working Directory.
getwd()

# We load the dataset into R, to run the Descriptive Analysis and EDA.
dataset <- read.csv("data/companydataset.csv")

# As we can see there in an auto-generated "X" variable-column in our data
# that R created because there is a blank column in the middle of our dataset.
colnames(dataset)

# We proceed by dropping that variable from our dataset.
dataset$X <- NULL

# And now we check for any NA's. As it can be observed there aren't any,
# so we proceed to the next stage.
sum(is.na(dataset))

str(dataset)

# Change of class to factor
dataset$Education <- as.factor(dataset$Education)
dataset$EnvironmentSatisfaction <- as.factor(dataset$EnvironmentSatisfaction)
dataset$JobInvolvement <- as.factor(dataset$JobInvolvement)
dataset$JobSatisfaction <- as.factor(dataset$JobSatisfaction)
dataset$PerformanceRating <- as.factor(dataset$PerformanceRating)
dataset$WorkLifeBalance <- as.factor(dataset$WorkLifeBalance)
dataset$BusinessTravel <- as.factor(dataset$BusinessTravel)
dataset$Department <- as.factor(dataset$Department)
dataset$EducationField <- as.factor(dataset$EducationField)
dataset$Gender <- as.factor(dataset$Gender)
dataset$MaritalStatus <- as.factor(dataset$MaritalStatus)
dataset$OverTime <- as.factor(dataset$OverTime)
dataset$JobRole <- as.factor(dataset$JobRole)
dataset$StockOptionLevel <- as.factor(dataset$StockOptionLevel)
dataset$JobLevel <- as.factor(dataset$JobLevel)
dataset$Left <- as.factor(dataset$Left)

# Change of label names for factors
dataset$Education <- factor(dataset$Education, levels=c(1,2,3,4,5), labels=c('Below College', 'College', 'Bachelor', 'Master', 'Doctor'))
dataset$EnvironmentSatisfaction <- factor(dataset$EnvironmentSatisfaction, levels=c(1,2,3,4), labels=c('Low', 'Medium', 'High', 'Very High'))
dataset$JobInvolvement <- factor(dataset$JobInvolvement, levels=c(1,2,3,4), labels=c('Low', 'Medium', 'High', 'Very High'))
dataset$JobSatisfaction <- factor(dataset$JobSatisfaction, levels=c(1,2,3,4), labels=c('Low', 'Medium', 'High', 'Very High'))
dataset$PerformanceRating <- factor(dataset$PerformanceRating, levels=c(1,2,3,4), labels=c('Low', 'Good', 'Excellent', 'Outstanding'))
dataset$WorkLifeBalance <- factor(dataset$WorkLifeBalance, levels=c(1,2,3,4), labels=c('Bad', 'Good', 'Better', 'Best'))

# Convert all integer variables to numeric
dataset$DistanceFromHome <- as.numeric(dataset$DistanceFromHome)
dataset$HourlyRate <- as.numeric(dataset$HourlyRate)
dataset$Age <- as.numeric(dataset$Age)
dataset$MonthlyIncome <- as.numeric(dataset$MonthlyIncome)
dataset$NumCompaniesWorked <- as.numeric(dataset$NumCompaniesWorked)
dataset$YearsAtCompany <- as.numeric(dataset$YearsAtCompany)
dataset$YearsInCurrentRole <- as.numeric(dataset$YearsInCurrentRole)
dataset$YearsSinceLastPromotion <- as.numeric(dataset$YearsSinceLastPromotion)
dataset$YearsWithCurrManager <- as.numeric(dataset$YearsWithCurrManager)
dataset$AnnualSalaryIncrease <- as.numeric(dataset$AnnualSalaryIncrease)
dataset$TotalWorkingYears <- as.numeric(dataset$TotalWorkingYears)
dataset$TrainingTimesLastYear <- as.numeric(dataset$TrainingTimesLastYear)

#_____________________________EDA of all variables (Univariate)____________________

# Creation of the numerical variables dataset
require(psych)
index <-  sapply(dataset,class) == "numeric"
dataset_numeric <- dataset[,index]

summary(dataset_numeric)
describe(dataset_numeric)

# Function to plot all of the numerical variables histograms
plot_all_histograms <- function(data_numeric) {
  n_vars <- ncol(data_numeric)
  
  n_cols <- 3
  n_rows <- 4
  
  par(mfrow = c(n_rows, n_cols))
  
  for (i in 1:n_vars) {
    hist(data_numeric[, i], 
         main = names(data_numeric)[i],
         xlab = names(data_numeric)[i])
  }
}

plot_all_histograms(dataset_numeric)

# Plot Density Plots
plot_all_density <- function(data_numeric) {
  n_vars <- ncol(data_numeric)
  
  n_cols <- 3
  n_rows <- 4
  
  par(mfrow = c(n_rows, n_cols))
  
  for (i in 1:n_vars) {
    plot(density(data_numeric[, i], na.rm = TRUE), 
         main = names(data_numeric)[i],
         xlab = names(data_numeric)[i])
  }
}

plot_all_density(dataset_numeric)

# Plot QQ plots
plot_all_qqplots <- function(dataset_numeric) {
  n_vars <- ncol(dataset_numeric)
  
  n_cols <- 3
  n_rows <- 4
  
  par(mfrow = c(n_rows, n_cols))
  
  for(i in 1:n_vars) {
    qqnorm(dataset_numeric[,i],
           main=names(dataset_numeric)[i])
    qqline(dataset_numeric[,i], col="red")
  }  
}

plot_all_qqplots(dataset_numeric)

# Plot Boxplots
plot_all_boxplots <- function(data_numeric) {
  n_vars <- ncol(data_numeric)
  
  n_cols <- 3
  n_rows <- 4
  
  par(mfrow = c(n_rows, n_cols))
  
  for (i in 1:n_vars) {
    boxplot(data_numeric[, i], 
            main = names(data_numeric)[i],
            ylab = names(data_numeric)[i])
  }
}

plot_all_boxplots(dataset_numeric)

# After plotting all the necessary plots we can observe that 
# the variable TrainingTimesLastYear is a discrete variable,
# and therefore we'll add it to the factor variables dataset.
# We'll also do the same with the variable NumCompaniesWorked,
# since it has a small range (0-9), and the qqplot displays step-like patterns. We'll split the data into categories,
# "0-1" category refers to young people, "2-4" refers to normal situations, "5-6" refer to job-hoppers, 
# and "7+" refer to extreme job-hoppers who possible are of old age as well
dataset_numeric <- dataset_numeric[,-c(5, 12)]
dataset$TrainingTimesLastYear <- cut(dataset$TrainingTimesLastYear,
                                     breaks = c(-1, 1, 3, 6),
                                     labels = c("Low (0-1)", 
                                                "Medium (2-3)", 
                                                "High (4-6)"))
dataset$NumCompaniesWorked <- cut(dataset$NumCompaniesWorked,breaks = c(-1, 1, 4, 6, 10), labels = c("0-1", "2-4", "5-6", "7+"))

# And also we ensure that each bin has enough observations.
table(dataset$NumCompaniesWorked)

# We also reduce the categories by grouping them in broader categories, for the 
# variables JobLevel and JobRole.
levels(dataset$JobLevel) <- c(
  "Junior",      # Level 1
  "Mid",         # Level 2
  "Senior",      # Level 3
  "Senior",      # Level 4
  "Senior"       # Level 5
)

dataset$JobRole <- as.character(dataset$JobRole)

dataset$JobRole[dataset$JobRole %in% 
                  c("Laboratory Technician", "Research Scientist", "Research Director")] <- "R&D"

dataset$JobRole[dataset$JobRole %in% 
                  c("Sales Executive", "Sales Representative")] <- "Sales"

dataset$JobRole[dataset$JobRole %in% 
                  c("Manufacturing Director", "Manager")] <- "Management"

dataset$JobRole[dataset$JobRole == "Human Resources"] <- "HR"

dataset$JobRole[dataset$JobRole == "Healthcare Representative"] <- "HealthcareRep"

dataset$JobRole <- as.factor(dataset$JobRole)

# Creation of factor variables dataset
index <-  sapply(dataset,class) == "numeric"
dataset_numeric <- dataset[,index] # Need to be re-run again to not include the two variables we removed

dataset_factor <- dataset[,!index]; n=nrow(dataset_numeric)
str(dataset_factor)

# Split the factor variables with the binary factor variables
# into two seperated datasets
dataset_binary_factor <- dataset_factor[,c(1,7,14)]
dataset_factor <- dataset_factor[,-c(1,7,14)]

# Barplots for binary variables
par(mfrow = c(1, 3))
for (i in 1:ncol(dataset_binary_factor)) {
  
  counts <- table(dataset_binary_factor[, i])
  percentages <- prop.table(counts) * 100
  
  bp <- barplot(counts, 
                main = names(dataset_binary_factor)[i],
                col = "gray",
                las = 1,
                ylim = c(0, max(counts) * 1.15))  # Extra space for labels
  
  # Add percentage labels on top of bars
  text(x = bp, 
       y = counts, 
       labels = paste0(round(percentages, 1), "%"),
       pos = 3, 
       cex = 0.9)
}
par(mfrow = c(1, 1))


# Barplots for all factor variables
par(mfrow = c(3, 3))
for (i in 1:9){
  barplot(table(dataset_factor[, i]), 
          main = names(dataset_factor)[i],
          cex.names = 0.7,
          las = 1)
}

# Possible multicolinearity problem!
table(dataset$Department, dataset$JobRole)  

par(mfrow = c(2, 3))
for (i in 10:15){
  barplot(table(dataset_factor[, i]), 
          main = names(dataset_factor)[i],
          las = 1)
}
par(mfrow=c(1,1))

#_____________________________EDA of all variables (Bivariate)____________________

# Before we use any correlation test we check the normality
# of the numeric dataset, using the Lilliefors test. 
install.packages("nortest")
library(nortest)

lilliefors_test <- function(data){
  
  results <- data.frame(
    Variable = character(),
    Statistic = numeric(),
    P_value = numeric()
  )
  
  for(col in names(data)){
    
    test <- lillie.test(data[[col]])
    results <- rbind(results,
                     data.frame(
                       Variable = col,
                       Statistic = round(test$statistic, 4),
                       P_value = round(test$p.value, 4)))
  }
  
  return(results)
}

lilliefors_test(dataset_numeric)

# To check the correlation between our numerical variables, we'll use the Spearman method
cor_matrix <- cor(dataset_numeric, method = "spearman", use = "complete.obs")

library(corrplot)
corrplot(cor_matrix, method="number")

# Spearman correlation with p-values
corr_result <- corr.test(dataset_numeric, method = "spearman", adjust = "none")

# Simple pairs plot of numeric variables
pairs(dataset_numeric, 
      main = "Scatterplot Matrix of Numeric Variables",
      pch = 19,
      cex = 0.5)

# plot boxplots in order to understand the relationship of the numerical variables
# with the target variable Left, so that we know what variables we should delete.
numeric_var_names <- names(dataset_numeric)
par(mfrow = c(3, 4))

for(names in numeric_var_names) {
  
  boxplot(dataset_numeric[[names]] ~ dataset$Left,
          xlab = "Left",
          ylab = names,
          main = names,
          col = c("lightgreen", "salmon")) # We need as intense as possible type of colors,
  # to succesfully visualize the relationship with
  # the variable Left. 
  
  # Add means (blue cirlces)
  means <- tapply(dataset_numeric[[names]], dataset$Left, mean)
  points(1:2, means, pch = 16, col = "blue", cex = 2)
}


par(mfrow = c(1, 1))

# Due to very high correlation, and weak relationship with the target variable Left,
# we'll remove the variables YearsInCurrentRole, and YearsWithCurrManager from our dataset. 

variables_to_remove <- c("YearsInCurrentRole","YearsWithCurrManager")

dataset  <- dataset[
  , !(names(dataset) %in% variables_to_remove)
]

# Now we create stacked barplots to observe which categorical variable
# affects employee turnover the most

# Get variable names
vars <- names(dataset_factor)

# PLOT 1: First 9 variables of the dataset_factor
par(mfrow = c(3, 3), mar = c(6, 4, 2, 1))

for(i in 1:9) {
  tbl <- table(dataset_factor[[vars[i]]], dataset_b$Left)
  prop <- prop.table(tbl, margin = 1)
  
  barplot(t(prop),
          main = vars[i],
          las = 1,
          col = c("lightgreen", "salmon"),
          cex.names =0.7)
}

# Add a non-square legend at bottom
par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), new = TRUE)
plot(0, 0, type = "n", bty = "n", xaxt = "n", yaxt = "n")
legend("bottom", 
       legend = c("Stayed", "Left"),
       fill = c("lightgreen", "salmon"),
       ncol = 2,
       bty = 'n', # Let's us remove the square from the legend
       cex = 1.2)

par(mfrow = c(1, 1))

# PLOT 2: Remaining 6 variables
par(mfrow = c(2, 3), mar = c(6, 4, 2, 1))

for(i in 10:15) {
  tbl <- table(dataset_factor[[vars[i]]], dataset_b$Left)
  prop <- prop.table(tbl, margin = 1)
  
  barplot(t(prop),
          main = vars[i],
          las = 1,
          col = c("lightgreen", "salmon"))
}

# Add a non-square legend at bottom
par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), new = TRUE)
plot(0, 0, type = "n", bty = "n", xaxt = "n", yaxt = "n")
legend("bottom", 
       legend = c("Stayed", "Left"),
       fill = c("lightgreen", "salmon"),
       ncol = 2,
       bty = 'n',
       cex = 1.2)

# Now we do a stacked barplot for the binary dataset 
# Get variable names (exclude Left)
vars <- names(dataset_binary_factor)
vars <- vars[vars != "Left"]

par(mfrow = c(1, 2), mar = c(5, 4, 2, 1), oma = c(3, 0, 0, 0))

for(i in 1:length(vars)) {
  
  tbl <- table(dataset_binary_factor[[vars[i]]], dataset_b$Left)
  prop <- prop.table(tbl, margin = 1)
  
  barplot(t(prop),
          main = vars[i],
          ylab = "Proportion",
          las = 1,
          col = c("lightgreen", "salmon"),
          ylim = c(0, 1))
}

# Add a square legend at bottom
par(fig = c(0, 1, 0, 1), oma = c(0, 0, 0, 0), mar = c(0, 0, 0, 0), new = TRUE)
plot(0, 0, type = "n", bty = "n", xaxt = "n", yaxt = "n")
legend("bottom", 
       legend = c("Stayed", "Left"),
       fill = c("lightgreen", "salmon"),
       ncol = 2,
       cex = 1.2)

par(mfrow = c(1, 1))

#__________________________Model Selection_______________________

# Before we proceed with the model selection section, we will apply a log tranformation,
# to the variable MontlyIncome, for a number of reasons. The most important ones,
# will be mentioned in the report.  
dataset$MonthlyIncome_Log <- log(dataset$MonthlyIncome)
dataset <- dataset[,-16] # Remove variable MonthlyIncome

# We start by producing the full model and then we apply changes, based on the 
# Generalized Variance Inflation Method. 
full_logit <- glm(Left~., data = dataset, family = "binomial")
summary(full_logit)

# Check multicolinearity
library(car)
vif(full_logit)

# Remove variable Department because of the extremely high Adj GVIF
full_logit_minus_Dept <- glm(Left~. -Department, data = dataset, family = "binomial")
summary(full_logit_minus_Dept)

# Check multicolinearity without Department
library(car)
vif(full_logit_minus_Dept)

# All values have an Adj GVIF below 3.16. So we keep that model as our base.
base_model <- full_logit_minus_Dept
summary(base_model)

# Create the metrics that will help us choose the final model.
overdispertion <- deviance(base_model)/df.residual(base_model)
mcfadden_r2 <- 1 - (deviance(base_model) / base_model$null.deviance)

# Create a table that evaluates models based on different metrics.
eval_measures <- data.frame(Method=c("Base model"), AIC=c(AIC(base_model)),
                            BIC=c(BIC(base_model)),
                            "Pseudo R2"=as.numeric(mcfadden_r2)[1],
                            "Overdispersion Ratio"=overdispertion)

# ==========AIC MODEL===========
aic <- step(base_model, direction='both', trace=F)
summary(aic)

aic_model <- glm(Left~BusinessTravel+DistanceFromHome+EducationField+EnvironmentSatisfaction+
                   Gender+JobInvolvement+JobLevel+JobRole+Age+JobSatisfaction+NumCompaniesWorked+OverTime+
                   WorkLifeBalance+YearsSinceLastPromotion+StockOptionLevel+TotalWorkingYears+
                   TrainingTimesLastYear+MonthlyIncome_Log, family = "binomial", data = dataset)

# Evaluation measures for the AIC model
οverdispertion <- deviance(aic_model)/df.residual(aic_model)
mcfadden_r2 <- 1 - (deviance(aic_model) / aic_model$null.deviance)

eval_measures <- rbind(eval_measures, c("AIC", AIC(aic_model), BIC(aic_model),
                                        as.numeric(mcfadden_r2)[1],
                                        οverdispertion))

# =========BIC MODEL============
bic <- step(base_model, direction='both',k=log(nrow(dataset)),trace=F)
summary(bic)

bic_model <- glm(Left ~ BusinessTravel + DistanceFromHome + EnvironmentSatisfaction + 
                   JobInvolvement + JobLevel + JobRole + NumCompaniesWorked + 
                   OverTime + YearsSinceLastPromotion + StockOptionLevel + TotalWorkingYears + 
                   MonthlyIncome_Log, family = "binomial", data = dataset)
summary(bic_model)

# Evaluation measures for the BIC model
οverdispertion <- deviance(bic_model)/df.residual(bic_model)
mcfadden_r2 <- 1 - (deviance(bic_model) / bic_model$null.deviance)

eval_measures <- rbind(eval_measures, c("BIC", AIC(bic_model), BIC(bic_model),
                                        as.numeric(mcfadden_r2)[1],
                                        οverdispertion))

# ========LASSO MODEL========
library(glmnet)
matrix <- model.matrix(base_model)[,-1]
lasso <- cv.glmnet(matrix, dataset$Left, alpha=1, family="binomial")
plot(lasso)

lasso1 <- glmnet(matrix, dataset$Left, alpha=1, family="binomial")
plot(lasso1)

lasso_1se_coefficients <- coef(lasso, s="lambda.1se")
lasso$lambda.1se


lasso_model <- glm(Left ~ BusinessTravel + DistanceFromHome + EducationField +
                     EnvironmentSatisfaction + Gender + JobInvolvement +
                     JobLevel + JobRole + Age + JobSatisfaction + MaritalStatus +
                     NumCompaniesWorked + OverTime + WorkLifeBalance +
                     StockOptionLevel + TotalWorkingYears + MonthlyIncome_Log,
                   data = dataset, family = 'binomial')
summary(lasso_model)

# Evaluation measures for the Lasso model
οverdispertion <- deviance(lasso_model)/df.residual(lasso_model)
mcfadden_r2 <- 1 - (deviance(lasso_model) / lasso_model$null.deviance)

eval_measures <- rbind(eval_measures, c("Lasso", AIC(lasso_model), BIC(lasso_model),
                                        as.numeric(mcfadden_r2)[1],
                                        οverdispertion))
# Do BIC on Lasso
lasso_bic <- step(lasso_model, direction = "both", trace = F, k=log(nrow(dataset)))
summary(lasso_bic)

lasso_bic_model <- glm(formula = Left ~ BusinessTravel + DistanceFromHome + EnvironmentSatisfaction + 
                         JobInvolvement + JobLevel + JobRole + Age + NumCompaniesWorked + 
                         OverTime + StockOptionLevel + MonthlyIncome_Log, family = "binomial", 
                       data = dataset)

# Evaluation measures for the Lasso+BIC model
οverdispertion <- deviance(lasso_bic_model)/df.residual(lasso_bic_model)
mcfadden_r2 <- 1 - (deviance(lasso_bic_model) / lasso_bic_model$null.deviance)

eval_measures <- rbind(eval_measures, c("Lasso with BIC", AIC(lasso_bic_model), BIC(lasso_bic_model),
                                        as.numeric(mcfadden_r2)[1],
                                        οverdispertion))

# Now do AIC on Lasso
lasso_aic <- step(lasso_model, direction = "both", trace=F)
summary(lasso_aic)

lasso_aic_model <- glm(Left ~ BusinessTravel + DistanceFromHome + EducationField + 
                         EnvironmentSatisfaction + Gender + JobInvolvement + JobLevel + 
                         JobRole + Age + JobSatisfaction + NumCompaniesWorked + OverTime + 
                         WorkLifeBalance + StockOptionLevel + TotalWorkingYears + 
                         MonthlyIncome_Log, family = "binomial", data = dataset)

# Evaluation measures for the Lasso+AIC model
οverdispertion <- deviance(lasso_aic_model)/df.residual(lasso_aic_model)
mcfadden_r2 <- 1 - (deviance(lasso_aic_model) / lasso_aic_model$null.deviance)

eval_measures <- rbind(eval_measures, c("Lasso with AIC", AIC(lasso_aic_model), BIC(lasso_aic_model),
                                        as.numeric(mcfadden_r2)[1],
                                        οverdispertion))

# Likelihood ratio test on the nested models
anova(bic_model, aic_model, test = "LRT")
anova(aic_model, base_model, test = "LRT")
anova(bic_model, base_model, test = "LRT")

# Implement Hosmer lemenow test on the BIC model.
install.packages("ResourceSelection")
library(ResourceSelection)
hoslem.test(as.numeric(dataset$Left == "Yes"), fitted(bic_model))
hoslem.test(as.numeric(dataset$Left == "Yes"), fitted(aic_model))

# Do a wald.test on the JobRole, and JobLevel as they don't seem to be
# that significant.
library(aod)

# Find positions
grep("JobRole", names(coef(bic_model)))

# Wald test
wald.test(b = coef(bic_model), Sigma = vcov(bic_model), Terms = 13:16)

# Find positions
grep("JobLevel", names(coef(bic_model)))

# Wald test
wald.test(b = coef(bic_model), Sigma = vcov(bic_model), Terms = 11:12)


# A likelihood ratio test comparing the fitted logistic regression model to the null model was conducted. 
# The test was highly significant (χ^2(25) = 395.32, p < 0.001), indicating that the predictors jointly improve 
# the model fit compared to the intercept-only model.
with(bic_model, null.deviance - deviance)
with(bic_model, df.null - df.residual)
with(bic_model, pchisq(null.deviance - deviance, df.null - df.residual, lower.tail = FALSE))


# RESULTS INTERPRETATION
confint(bic_model)
# Interpretation: for example Employees with Overtime have 6 times higher odds,
# of leaving compared to those without overtime (baseline). 
exp(cbind(coef(bic_model), confint(bic_model)))
