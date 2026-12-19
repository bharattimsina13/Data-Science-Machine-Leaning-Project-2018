# Missing Value Handling

data("BostonHousing")

# MICE Package
#Precisely, the methods used by this package are:

#PMM (Predictive Mean Matching)  – For numeric variables
#logreg(Logistic Regression) – For Binary Variables( with 2 levels)
#polyreg(Bayesian polytomous regression) – For Factor Variables (>= 2 levels)
#Proportional odds model (ordered, >= 2 levels)

#prodNA prdouces missing values artificially. Generate 10% missing values at Random 

library(mice)
library(lattice)
library(missForest)

View(iris)

iris.mis <- prodNA(iris, noNA = 0.1)

summary(iris.mis)

#remove categorical variables
iris.mis <- subset(iris.mis, select = -c(Species))
summary(iris.mis)

# md.pattern() returns a tabular form of missing value present in each variable in a dataset

md.pattern(iris.mis)

#hist(iris.mis)

install.packages("VIM")
library(VIM)
mice_plot <- aggr(iris.mis, col=c('navyblue','yellow'),
                    numbers=TRUE, sortVars=TRUE,
                    labels=names(iris.mis), cex.axis=.7,
                    gap=3, ylab=c("Missing data","Pattern"))


#Impute data

imputed_Data <- mice(iris.mis, m=5, maxit = 50, method = 'pmm', seed = 500)
summary(imputed_Data)


#check imputed values
imputed_Data$imp$Sepal.Width

#get complete data ( 2nd out of 5)
completeData <- complete(imputed_Data,3)


#build predictive model
fit2 <- with(data = iris.mis, exp = lm(Sepal.Width ~ Sepal.Length + Petal.Width))

#combine results of all 5 models
library(broom)
combine <- tidy(fit2)
summary(combine)

augment(fit2)

glance(fit2)



