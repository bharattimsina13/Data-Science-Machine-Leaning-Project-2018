mydata= read.csv("https://sites.google.com/site/pocketecoworld/german_credit.csv")

# Check types of variables
str(mydata)

# Check number of rows and columns
dim(mydata)

names(mydata)

# Make dependent variable as a factor (categorical)
mydata$Creditability = as.factor(mydata$Creditability)


library(randomForest)
set.seed(71) 
rf <-randomForest(Creditability~.,data=mydata, ntree=500) 
print(rf)

# -1 is used as dataset contains dependent variable as well.

floor(sqrt(ncol(mydata) - 1))

# Find the optimal mtry value
#Select mtry value with minimum out of bag(OOB) error.
mtry <- tuneRF(mydata[-1],mydata$Creditability, ntreeTry=500,
               stepFactor=1.5,improve=0.01, trace=TRUE, plot=TRUE)
best.m <- mtry[mtry[, 2] == min(mtry[, 2]), 1]
print(mtry)
print(best.m)


set.seed(71)
rf <-randomForest(Creditability~.,data=mydata, mtry=best.m, importance=TRUE,ntree=500)
print(rf)

#Evaluate variable importance
importance(rf)
varImpPlot(rf)

varUsed(rf)

#Prediction and Calculate Performance Metrics

pred1=predict(rf,type = "prob")

library(ROCR)
perf = prediction(pred1[,2], mydata$Creditability)

# 1. Area under curve
auc = performance(perf, "auc")
auc

# 2. True Positive and Negative Rate
pred3 = performance(perf, "tpr","fpr")

pred3

getTree(rf, 1, labelVar = T)

# 3. Plot the ROC curve
plot(pred3,main="ROC Curve for Random Forest",col=2,lwd=2)
abline(a=0,b=1,lwd=2,lty=2,col="gray")


