summary(iris)

dim(iris)

colSums(is.na(iris))

#install package and load library
install.packages("Hmisc")
library(Hmisc)
library(lattice)
library(missForest)

#seed missing values ( 10% )
iris.mis <- prodNA(iris, noNA = 0.1)
summary(iris.mis)

# impute with mean value
iris.mis$imputed_mean1 <- with(iris.mis, impute(Sepal.Length, mean))

# impute with random value
iris.mis$sl_imputed_random <- with(iris.mis, impute(Sepal.Length, '-999'))

#similarly you can use min, max, median to impute missing value

#using argImpute
impute_arg <- aregImpute(~ Sepal.Length + Sepal.Width + Petal.Length + Petal.Width +
                             Species, data = iris.mis, n.impute = 5)

impute_arg

#check imputed variable Sepal.Length
mean(impute_arg$imputed$Sepal.Length)

mean(iris.mis$Sepal.Length, na.rm = T)

mean(iris$Sepal.Length)
