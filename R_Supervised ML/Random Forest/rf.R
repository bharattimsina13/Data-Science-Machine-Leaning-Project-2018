# Read Data
data <- CTG
str(data)
data$NSP <- as.factor(data$NSP)
table(data$NSP)


# Data Partition
set.seed(123)
ind <- sample(2, nrow(data), replace = TRUE, prob = c(0.7, 0.3))
train1 <- data[ind==1,]
test1 <- data[ind==2,]
table(train1$NSP)

# Random Forest
library(randomForest)
library(nlme)
set.seed(222)
rf <- randomForest(NSP~., data=train1,
                   ntree = 300,
                   mtry = 8,
                   importance = TRUE,
                   proximity = TRUE, na.action=na.exclude)
print(rf)
table(train1$NSP)
attributes(rf)

# Prediction & Confusion Matrix - train data
library(caret)
p1 <- predict(rf, train1)
confusionMatrix(p1, train1$NSP)

# Prediction & Confusion Matrix - test data
table(test1$NSP)
p2 <- predict(rf, test1)
confusionMatrix(p2, test1$NSP)

# Error rate of Random Forest
plot(rf)

# Tune mtry
#t <- tuneRF(train1[,-22], train1[,22],stepFactor = 0.5,plot = TRUE,ntreeTry = 300,trace = TRUE,improve = 0.05)

# No. of nodes for the trees
hist(treesize(rf),
     main = "No. of Nodes for the Trees",
     col = "green")

# Variable Importance
varImpPlot(rf,
           sort = T,
           n.var = 10,
           main = "Top 10 - Variable Importance")
importance(rf)

varImpPlot(rf)
varUsed(rf)

# Partial Dependence Plot
partialPlot(rf, train1, ASTV, "2")

# Extract Single Tree
getTree(rf, 2, labelVar = TRUE)

# Multi-dimensional Scaling Plot of Proximity Matrix
MDSplot(rf, train1$NSP)
