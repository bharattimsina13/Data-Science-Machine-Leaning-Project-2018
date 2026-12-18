install.packages("Hmisc")
library(Hmisc)
library(psych)

# load internal dataset using data()

data("iris")

# Variable Identification

str(iris)

contents(iris)

#Univariate Analysis

#For numeric var visualize use hist()

hist(iris$Sepal.Length)

#For Categoric vars
barchart(iris$Species)

# Get summary report on vars

summary(iris$Sepal.Length)

summary(iris$Species)

describe(iris$Sepal.Length)

describe(iris)

#find outliers using boxplot
boxplot(iris$Sepal.Width)

table(iris$Species)

ClustIris <- iris[-c(5)]

# Bivariate Analysis

library(corrplot)
cor(iris$Sepal.Length, iris$Sepal.Width)

cor(iris)

plot(iris$Sepal.Length,iris$Sepal.Width)

corrplot(ClustIris)






