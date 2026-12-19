install.packages("car","caret","corrplot")

install.packages("corrplot")
library(ggplot2)
library(lattice)
library(car)
library(caret)
library(corrplot)
library(carData)

#Loading data

carsdat <- mtcars

data("mtcars")

View(mtcars)

# Looking at variables
str(mtcars)
library(Hmisc)
library(psych)
contents(mtcars)

head(mtcars)

tail(mtcars)

summary(mtcars)
psych::describe(mtcars)


# Data Preparation

# Make sure categorical variables are stored as factors

mtcars$am   = as.factor(mtcars$am)
mtcars$cyl  = as.factor(mtcars$cyl)
mtcars$vs   = as.factor(mtcars$vs)
mtcars$gear = as.factor(mtcars$gear)

hist(mtcars$hp)

# Identifying and Correcting Collinearity

#Dropping dependent variable for calculating Multicollinearity
mtcars_a = subset(mtcars, select = -c(mpg))

#Identifying numeric variables
numericData <- mtcars_a[sapply(mtcars_a, is.numeric)]

numericData

#Calculating Correlation
descrCor <- cor(numericData)

# Print correlation matrix and look at max correlation
print(descrCor)

# Visualize Correlation Matrix
corrplot(descrCor, order = "FPC", method = "color", type = "lower", tl.cex = 0.7, tl.col = rgb(0, 0, 0))

# Checking Variables that are highly correlated
highlyCorrelated = findCorrelation(descrCor, cutoff=0.7)

print(highlyCorrelated)

#Identifying Variable Names of Highly Correlated Variables
highlyCorCol = colnames(numericData)[highlyCorrelated]

#Print highly correlated attributes
highlyCorCol


dat3 <- subset(mtcars, select = -c(hp,disp,wt))
View(dat3)


#Build Linear Regression Model
fit = lm(mpg ~ ., data=dat3)

#Check Model Performance
summary(fit)
print(fit)

#Extracting Coefficients

anova(fit)

par(mfrow=c(2,2))
plot(fit)

data4 <- subset(dat3, select = -c(carb))
data4

#Build Linear Regression Model2
fit1 = lm(mpg ~ ., data=data4)
View(data4)

#Check Model Performance
summary(fit1)
summary(fit)

#Extracting Coefficients
summary(fit1)$coeff
anova(fit, fit1)


#Stepwise Selection based on AIC
library(MASS)
step <- stepAIC(fit, direction="both")
summary(step)


#Backward Selection based on AIC
step <- stepAIC(fit, direction="backward")
summary(step)



#Forward Selection based on AIC
step <- stepAIC(fit, direction="forward")
summary(step)


#Stepwise Selection with BIC
n = dim(dat3)[1]
stepBIC = stepAIC(fit,k=log(n))
summary(stepBIC)


testpred<- predict(fit, newdata = tail(dat3, 8))

testpred



