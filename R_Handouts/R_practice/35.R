#R : CONVERTING MULTIPLE NUMERIC VARIABLES TO FACTOR
#Converting Numeric Variables to Factor
#Using Column Index Numbers
names <- c(1:3,5)
mydata[,names] <- lapply(mydata[,names] , factor)
str(mydata)


#2. Using Column Names
names <- c('Credit' ,'Balance')
mydata[,names] <- lapply(mydata[,names] , factor)
str(mydata)


#Converting all variables
col_names <- names(mydata)
mydata[,col_names] <- lapply(mydata[,col_names] , factor)
mydata[,col_names]


#Converting all numeric variables
mydata[sapply(mydata, is.numeric)] <- lapply(mydata[sapply(mydata, is.numeric)], as.factor)
mydata[sapply(mydata, is.numeric)]


#Checking unique values in a variable and convert to factor only those variables having unique count less than 4
col_names <- sapply(mydata, function(col) length(unique(col)) < 4)
mydata[ , col_names] <- lapply(mydata[ , col_names] , factor)
mydata[ , col_names]
