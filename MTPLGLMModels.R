#Load Libraries
library(broom)
library(dplyr)
library(Hmisc)
library(purrr)
library(car)
library(tidyr)
library(stargazer)

dffs <- read.csv("dffs.csv", check.names = FALSE)

#Transmute the data into desired paramters
dffs_revisedfreqsev <- dffs %>%
  transmute(
    `Age Group` = factor(
      replace_na(na_if(`Age Group`, "\\N"), "86-99")),
    BM_Group = cut(BonusMalus,
                   breaks = c(-Inf, 50, 75, 99, 100, Inf),
                   labels = c("50", "51-75", "76-99", "100", "101+")),
    VehPower,
    VehAge,
    VehBrand = factor(VehBrand),
    VehGas = factor(VehGas),
    Area = factor(Area),
    Region = factor(Region),
    Density,
    ClaimNb,
    Exposure,
    `Claim Amount`
  )

#Randomizes data and splits data into training and validation splits.
set.seed(12345) 
dffs_revisedfreqsev_sample_fraction <- 0.80
dffs_training_rows <- sample(1:nrow(dffs_revisedfreqsev), size = nrow(dffs_revisedfreqsev) * dffs_revisedfreqsev_sample_fraction, replace = FALSE)
dffs_train <- dffs_revisedfreqsev [dffs_training_rows,]
dffs_validation <- dffs_revisedfreqsev [-dffs_training_rows,]


#Frequency GLM model
freqmodel <- glm(ClaimNb~. - Exposure  -`Claim Amount` - Density, family=poisson(link=log), data=dffs_train, offset=log(Exposure), y=FALSE, model=FALSE)
tidy(freqmodel)
Anova(freqmodel, type = "II", test.statistic = "LR")


#Density has highest p-values, performing backward elimination

#Severity GLM Model
sevmodel <- glm((`Claim Amount` / ClaimNb) ~. -Exposure -Density   
                     ,
                family = Gamma(link = "log"),
                data = dffs_train,
                subset = ClaimNb > 0 & `Claim Amount` > 0,
                weights = ClaimNb,
                y = FALSE, model = FALSE)
tidy(sevmodel)
Anova(sevmodel, type = "II", test.statistic = "LR")
#Density has highest p-value, performing backwards elimination.
#Despite most variables exceeding my p-value threshold, I decided to stop the elimination here, because some categories are still statistically significant, and I think these differences 
#Are pretty important for differentiating between policyholders.

#Validation Prediction
annual <- dffs_validation
annual$Exposure <- 1
dffs_validation$pred_freq <- predict(freqmodel, newdata = annual, type = "response")
dffs_validation$pred_sev  <- predict(sevmodel, newdata = dffs_validation,
                                     type = "response")
dffs_validation$pure_premium <- dffs_validation$pred_freq * dffs_validation$pred_sev

# Frequency: predicted / actual
sum(dffs_validation$pred_freq * dffs_validation$Exposure) /
  sum(dffs_validation$ClaimNb)

# Severity: predicted / actual
v <- subset(dffs_validation, ClaimNb > 0 & `Claim Amount` > 0)
sum(v$pred_sev * v$ClaimNb) / sum(v$`Claim Amount`)

# Gain chart
d <- dffs_validation[order(-dffs_validation$pure_premium), ]
cum_exp  <- cumsum(d$Exposure) / sum(d$Exposure)
cum_loss <- cumsum(d$`Claim Amount`) / sum(d$`Claim Amount`)

plot(c(0, cum_exp), c(0, cum_loss), type = "l", lwd = 2,
     xlab = "Share of exposure (riskiest first)",
     ylab = "Share of actual claim cost",
     main = "Gain chart (validation)")
abline(0, 1, lty = 2)

# Share of claim cost in the riskiest 20%
approx(cum_exp, cum_loss, xout = 0.2, ties = max, rule = 2)$y

sum(dffs_validation$pure_premium * dffs_validation$Exposure) /
  sum(dffs_validation$`Claim Amount`)

sum(dffs_validation$`Claim Amount`[dffs_validation$ClaimNb == 0])


#Actual Data Prediction
annual2 <- dffs_revisedfreqsev
annual2$Exposure <- 1

dffs_revisedfreqsev$PredFrequency <- predict(freqmodel, newdata = annual2,
                                         type = "response")
dffs_revisedfreqsev$PredSeverity  <- predict(sevmodel, newdata = dffs_revisedfreqsev,
                                         type = "response")



dffs_revisedfreqsev$Pure_Premium <- dffs_revisedfreqsev$PredFrequency *
  dffs_revisedfreqsev$PredSeverity 

dffs_revisedfreqsev$Gross_Premium <- dffs_revisedfreqsev$Pure_Premium/.6
summary(dffs_revisedfreqsev[, c("PredFrequency", "PredSeverity", "Pure_Premium", "Gross_Premium")])

# Frequency: predicted / actual
sum(dffs_revisedfreqsev$PredFrequency * dffs_revisedfreqsev$Exposure) /
  sum(dffs_revisedfreqsev$ClaimNb)

#Severity


v2 <- subset(dffs_revisedfreqsev, ClaimNb > 0 & `Claim Amount` > 0)
v2$pred_total <- v2$PredSeverity * v2$ClaimNb

# Overall predicted / actual
sum(v2$pred_total) / sum(v2$`Claim Amount`)

#write.csv(dffs, "dffs.csv", row.names = FALSE)
write.csv(dffs_revisedfreqsev, "dffs_revisedfreqsev.csv", row.names = FALSE)


