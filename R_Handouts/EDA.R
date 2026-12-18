install.packages("dtplyr","wordcloud")

library(dplyr)
library(dtplyr)
library(data.table)
library(psych)

# Data importing 

irisdata<-read.csv("C:/Users/Bal/Desktop/Eminent_Info/DataSets/iris.csv", header = T, na.strings = ".")

irisdata <- fread("C:/Users/Bal/Desktop/Eminent_Info/DataSets/iris.csv", header = T, na.strings = ".")

# Calculate basic descriptive statistics

summary(irisdata)
describe(irisdata)

# To calculate summary of a particular column, say third column, you can use the following syntax :
  
summary( irisdata[3])

summary(irisdata$species)

# Lists name of variables in a dataset 

names(irisdata)


# Calculate number of rows in a dataset

nrow(irisdata)

# Calculate number of columns in a dataset

ncol(ClustIris)


# List structure of a dataset 

str(irisdata)

# See first 6 rows of dataset 

head(irisdata)
tail(irisdata)

cor(ClustIris)

# First n rows of dataset

head(irisdata, n=5) 


# Select random rows from a dataset

sample_n(irisdata, 5)

# Selecting N% random rows

library(dplyr)
train<-sample_frac(irisdata, 0.7)


# Data Partitioning

train<- irisdata[1:100,]
test<- irisdata[101:150,]



# Number of missing values

# The function below returns number of missing values in each variable of a dataset. 

colSums(is.na(irisdata))

sapply(irisdata, function(y) sum(is.na(y)))

# Number of missing values in a single variable 

sum(is.na(irisdata$sepal_width))


# Check the dimensionality

dim(irisdata)

# Attributes

attributes(irisdata$species)
irisdata[1:10, "species"]

# For frequency

table(irisdata$sepal_length)

#  PLpotting the data

pie(table(irisdata$species))

#  Produce histograms

hist(irisdata$sepal_length)

# Variance of Sepal.Length
var(irisdata$sepal_length)
attach(iris)

plot(Sepal.Length, Sepal.Width)

# Covariance of two variables
cov(irisdata$sepal_length, irisdata$petal_length)



# Correlation of two variables
cor(irisdata$sepal_length, irisdata$petal_length)


#  density of a variable

plot(density(irisdata$sepal_length))

plot(irisdata$sepal_length, irisdata$sepal_width)



rm(X1)




