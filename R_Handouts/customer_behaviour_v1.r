getwd()

setwd("C:\\Users\\Bal\\Desktop\\Projects\\FirstAmericanPvtLtd\\")
install.packages("ggplot2")

library(ggplot2)

file_loc <- "C:\\Users\\Bal\\Desktop\\Projects\\FirstAmericanPvtLtd\\"

#Reading data from local machine 
train12 <- read.csv("traindata.csv",na.strings = c('','NA','?',NA))


test <- read.csv(paste(file_loc,"testdata.csv",sep = "\\"),na.strings = c('','NA','?',NA))
train <- fread(paste(file_loc,"traindata.csv",sep = "\\"),na.strings = c('','NA','?',NA))
train <- read.csv(paste(file_loc,"traindata.csv",sep = "\\"),na.strings = c('','NA','?',NA))


library(data.table)
View(train)

#Order/sort the User ID's

#train <- train[order(train$User_ID),]

train <- train[order(train$User_ID),]
head(train)
tail(train)

library(psych)
View(train)

install.packages("psych")
library(psych)

?describe()

dim(train)

str(train)

summary(train)

describe(train)

summary(train$Product_Category_1)
summary(test$Product_Category_1)

#Replacing the missing values to not to loose the buying pattern
train$Product_Category_2 <- as.character(train$Product_Category_2)
train[which(is.na(train$Product_Category_2)==T),]$Product_Category_2 <- "Missing"
train$Product_Category_3 <- as.character(train$Product_Category_3)
train[which(is.na(train$Product_Category_3)==T),]$Product_Category_3 <- "Missing"
test$Product_Category_2 <- as.character(test$Product_Category_2)
test[which(is.na(test$Product_Category_2)==T),]$Product_Category_2 <- "Missing"
test$Product_Category_3 <- as.character(test$Product_Category_3)
test[which(is.na(test$Product_Category_3)==T),]$Product_Category_3 <- "Missing"

train$Marital_Status <- ifelse(train$Marital_Status==0,"NON Married","Married")
test$Marital_Status <- ifelse(test$Marital_Status==0,"NON Married","Married")

str(train)
#convert variables as factors
train$Product_Category_1 <- as.factor(train$Product_Category_1)
test$Product_Category_1 <- as.factor(test$Product_Category_1)
train$Occupation <- as.factor(train$Occupation)
test$Occupation <- as.factor(test$Occupation)
train$Product_Category_2 <- as.factor(train$Product_Category_2)
test$Product_Category_2 <- as.factor(test$Product_Category_2)
train$Marital_Status <- as.factor(train$Marital_Status)
test$Marital_Status <- as.factor(test$Marital_Status)
train$Product_Category_3 <- as.factor(train$Product_Category_3)
test$Product_Category_3 <- as.factor(test$Product_Category_3)


#making classwise data sets
train <- data.frame(unclass(train))
train <- head(train,233599)
str(train)
test <- data.frame(unclass(test))
str(test)

#checking the missing values
sort(colSums(is.na(train)),decreasing = T)
sort(colSums(is.na(test)),decreasing = T)
unique(train$Marital_Status)
names(train)

#summary(train)

# describe(train$Product_Category_1, na.rm = T)

#Multi-linear Regression model
var <- setdiff(names(train),c("Purchase","Product_ID","User_ID"))
Formula <- as.formula(paste('Purchase',paste(var,collapse = '+'),sep = '~'))

Formula

fit <- lm(Formula,data=train)
par(mfrow = c(2, 2))  # Split the plotting panel into a 2 x 2 grid
plot(fit)  # Plot the model information

summary(fit)
coef(summary(fit))
anova(fit)
plot(fit$residuals)

#prediction
test$Purchase <- predict.lm(fit,data=test) 

head(test$Purchase)

summary(test$Purchase)

print(test$Purchase)


#Model validation
rmse <- function(y, f) { sqrt(mean( (y-f)^2 )) }
rmse(log(train$Purchase,base=10),predict(fit,newdata=train))
rmse(log(test$Purchase,base=10),predict(fit,newdata=test))
coefficients(fit)

#Residuals
summary(log(train$Purchase,base=10) - predict(fit,newdata=train))
summary(log(test$Purchase,base=10) - predict(fit,newdata=test))

sample <- test[c("User_ID","Product_ID","Purchase")]
sample$Purchase <- round(sample$Purchase)

summary(sample)

#File output
write.csv(sample,file = "Sample_Submission.csv",row.names = F)

#random forest
library(randomForest)
rf <- randomForest(Formula,data = train,ntree=300,mtry=4,importance = T, proximity= T)