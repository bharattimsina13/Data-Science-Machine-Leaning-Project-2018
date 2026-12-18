library(data.table)
library(dplyr)

traindata <- read.csv("C:\\Users\\Bal\\Desktop\\Projects\\FirstAmericanPvtLtd\\traindata.csv",sep=',',na.strings = c('NA','',NA))
traindata <- fread("C:\\Users\\Bal\\Desktop\\Projects\\FirstAmericanPvtLtd\\traindata.csv",sep=',',na.strings = c('NA','',NA))

rm(traindata1)

dim(traindata)

head(traindata)
tail(traindata)
summary(traindata)
#prop.table(table(is.na(traindata)))*100
miss <- traindata[which(is.na(traindata$Product_Category_3)==T&is.na(traindata$Product_Category_2)==T),]
not_miss <- traindata[which(is.na(traindata$Product_Category_2)==F),]


dim(miss)
dim(not_miss)
View(miss)
View(not_miss)
summary(not_miss)

sort(unique(traindata$Product_Category_3))
install.packages("pastecs")
options(scipen = T,digits = 3)
library(pastecs)
#stat.desc(traindata[names(var[!var%in%"factor"])])
str(traindata)
var <- sapply(traindata,class)

xyz = lm(Purchase~.,data=not_miss)

summary(xyz)
