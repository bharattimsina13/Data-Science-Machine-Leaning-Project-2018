#sample data of if else and nested if else
set.seed(123)
mydata = data.frame(x1 = seq(1,20,by=2),
                    x2 = sample(100:200,10,FALSE),
                    x3 = LETTERS[1:10])
mydata


#Simple IF ELSE Statement
mydata$x4 = ifelse(mydata$x2>150,1,0)
mydata$x4


#Create variable in a new data frame
x = ifelse(mydata$x2>150,1,0)
newdata = cbind(x,mydata)
x
newdata


#Apply ifelse() on Character Variables
mydata$y = ifelse(mydata$x3 %in% c("A","D") ,mydata$x1*2,mydata$x1*3)
mydata$y


#Nested If ELSE Statement in R
mydata$y = ifelse(mydata$x3 %in% c("A","B") ,mydata$x1*2,
                  ifelse(mydata$x3 %in% c("C","D"), mydata$x1*3,
                         mydata$x1*4))
mydata$y


mydata$y = with(mydata, ifelse(x3 %in% c("A","B") , x1*2,
                               ifelse(x3 %in% c("C","D"), x1*3, x1*4)))
mydata$y


#Use OR and AND Operators
ifelse(mydata$x1<10 & mydata$x2>150,1,0)


#The | symbol is used to perform OR conditions
ifelse(mydata$x1<10 | mydata$x2>150,1,0)


#Count cases where condition meets
sum(ifelse(mydata$x1<10 | mydata$x2>150,1,0))

#If Else Statement : Another Style
k = 99
if(k > 100) 1 else 0


#If..Else If..Else Statements
k = 100
if(k > 100){
  print("Greater than 100")
} else if (k < 100){
  print("Less than 100")
} else {
  print ("Equal to 100")
}


#If Else in Popular Packages

# dplyr package
library(dplyr)
x=c(1,NA,2,3)
if_else(x%%2==0, "Multiple of 2", "Not a multiple of 2", "Missing")

