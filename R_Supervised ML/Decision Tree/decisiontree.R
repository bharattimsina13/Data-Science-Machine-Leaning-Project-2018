#Read data file

View(CTG)

data <- CTG
str(data)
data$NSPF <- factor(data$NSP)
summary(data)

#Partition data into train and validation sample datasets
set.seed(1234)
partdata <- sample(2,nrow(data), replace =TRUE, prob =c(0.8,0.2) )
train <- data[partdata==1,]
validation <- data[partdata==2,]

View(train)
summary(train)

#Decision tree with party
library(party)
mytree <- ctree(NSPF~LB+AC+FM, data=train, controls=ctree_control(mincriterion=0.99, minsplit=500))
print(mytree)
plot(mytree)

# Prediction

x1<-predict(mytree,validation, type = "prob")

x1[1:10]


#Decision tree with rpart
library(rpart)
library(rpart.plot)
tree1 <- rpart(NSPF~LB+AC+FM, train)
tree1
rpart.plot(tree1, extra = 1)

# Prediction

predict(tree1,validation, type = "prob")


#Misclassification error on train data
table(train$NSPF)
tab<-table(predict(mytree), train$NSPF)
print(tab)
1-sum(diag(tab))/sum(tab)
sum(diag(tab))/sum(tab)

View(validation)

#Misclassification error on validation data
table(validation$NSPF)
testpredict <- predict(mytree, newdata = validation)
tab<-table(testpredict, validation$NSPF)
print(tab)
1-sum(diag(tab))/sum(tab)
sum(diag(tab))/sum(tab)
