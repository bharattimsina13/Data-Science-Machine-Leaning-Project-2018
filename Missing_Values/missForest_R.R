#missForest
install.packages("missForest")
library(missForest)

View(iris)

#seed 10% missing values
iris.mis <- prodNA(iris, noNA = 0.1)
summary(iris.mis)

#impute missing values, using all parameters as default values
iris.imp <- missForest(iris.mis)
iris.imp <- missForest(iris.mis, variablewise = T)
iris.imp <- missForest(iris.mis, variablewise = T, verbose = T)
iris.imp <- missForest(iris.mis, variablewise = T, verbose = T, maxiter = 3)
iris.imp <- missForest(iris.mis, variablewise = T, verbose = T, maxiter = 3, ntree = 10)

summary(iris.imp)

#check imputed values
iris.imp$ximp
head(iris.imp$ximp, 10)

#check imputation error
iris.imp$OOBerror

#comparing actual data accuracy
iris.err <- mixError(iris.imp$ximp, iris.mis, iris)
iris.err

library(randomForest)

model1 =randomForest(iris, mtry = 5,ntree = 10)

model2 = randomForest(iris.mis, mtry=5,ntree = 10)

model3 = randomForest(iris.imp,mtry = 5,ntree = 10)

head(iris,10)

head(iris.mis, 10)

head(iris.imp$ximp,10)
