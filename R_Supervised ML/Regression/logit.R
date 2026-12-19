# Logistic Regression

# Read data file
mydata <- read.csv(file.choose(), header = T)

library(Hmisc)

contents(mydata)

mydata = data.frame(mydata)
str(mydata)

dim(mydata)

table(mydata$rank)

mydata$admit <- as.factor(mydata$admit)
mydata$rank <- as.factor(mydata$rank)


# Two-way table of factor variables (crosstabulation (xtabs))
xtabs(~admit + rank, data = mydata)

# Partition data - train (80%) & test (20%)
set.seed(1234)
ind <- sample(2, nrow(mydata), replace = T, prob = c(0.8, 0.2))
train <- mydata[ind==1,]
test <- mydata[ind==2,]

summary(train)
summary(test)

View(train)

colSums(is.na(train))
colSums(is.na(test))

#cor(train)

cor(train$gpa,train$gre)

cor(train$gpa, train$gre, method = "kendal")

chisq.test(train$gre)
chisq.test(train$gpa)

hist(mydata$gre)
hist(mydata$gpa)
hist(train$gre)
hist(test$gpa)

View(train)
View(test)
View(mydata)

boxplot(train$gre)
boxplot(train$gpa)
boxplot(test$gre)
boxplot(test$gpa)

# Logistic regression model
mymodel <- glm(admit ~ gpa + rank, data = train, family = 'binomial')
summary(mymodel)
attributes(mymodel)

# Prediction

# logistic function ln (p/1-p) = b0 +b1x1+b2x2+b3x3+......+bnxn =y
#here p is prob of accepting, 1-p is prob of rejecting (y= ln(p/1-p)) => p/1-p = expy => p = expy/1+expy
p1 <- predict(mymodel, train, type = 'response')
head(p1)
p1
head(train)

summary(p1)


# Misclassification error - train data
pred1 <- ifelse(p1>0.5, 1, 0)

pred1

tab1 <- table(Predicted = pred1, Actual = train$admit)
tab1

sum(diag(tab1))/sum(tab1)

1 - sum(diag(tab1))/sum(tab1)

table(train$admit)

# Misclassification error - test data
p2 <- predict(mymodel, test, type = 'response')
head(p2)
head(test)
pred2 <- ifelse(p2>0.5, 1, 0)
tab2 <- table(Predicted = pred2, Actual = test$admit)
tab2

sum(diag(tab2))/sum(tab2)

1 - sum(diag(tab2))/sum(tab2)

table(test$admit)

# Goodness-of-fit test
gg = with(mymodel, pchisq(null.deviance - deviance, df.null-df.residual, lower.tail = F))
gg



