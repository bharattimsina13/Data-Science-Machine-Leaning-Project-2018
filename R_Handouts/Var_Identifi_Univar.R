
load("binary.rdata")
binary13 <- as.data.frame(binary)
View(binary13)
library(Hmisc)
# Variable Indentification

str(binary13)

dim(binary13)

contents(binary13)

summary(binary13$gre)

binary13$rank = as.factor(binary13$rank)

View(binary13)

# Univariate Analysis

mean(binary13$gre)

median(binary13$gre)

var(binary13$gre)

sd(binary13$gre)

min(binary13$gre)

max(binary13$gre)

summary(binary13$gre)

mad(binary13$gre)

library(psych)
kurtosi(binary13$gre)

describe(binary13$gre)

# Finding missing values in a variable

contents(binary13)

# standardize input columns

binary13$gre = scale(binary13$gre, center = T)

summary(binary13$gre)

hist(binary13$gre)

binary13$gre

# using Boxplot 

boxplot(binary13$gre)

# Bivariate Analysis

cor(binary13$gre, binary13$gpa)

cor(binary13$admit, binary13$gpa)

#Find significance of variable

chisq.test(binary13$gre)

chisq.test(binary13$gpa)

chisq.test(binary2$rank)

str(binary2)

# Standardization

binary2$rank <- as.factor(binary2$rank)

binary2$gre <- scale(binary2$gre)
binary2$gpa <- scale(binary2$gpa)
summary(binary2$gpa)

# 



