#  Write your first equation in R

5*4

# The # character at the beginning of a line signifies a comment.
#simple calculator
3*3

#The operator "<-" (without quotes) is equivalent to "=" sign . You can use either of the operators.

a<-12
b<-10
c<-a+b
c

a=10
b=12
c=a+b
c

#The getwd() function shows the working directory
getwd()

#The setwd() function tells R where you would like your files to save (changes the working directory).

setwd("C:/Users/ASHOK KUMAR/OneDrive/Documents/R/practices")

#The c function is widely used to combine values to form a vector

x =c(1,2,3)
mean(x)

# R uses NA to represent Not Available, or missing values.

x =c(1,2,3,NA,5)
sum(x)

# To calculate sum excluding NA, use na.rm =  TRUE (By default, it is FALSE).

x =c(1,2,3,NA,5)
sum(x)
sum(x, na.rm =  TRUE)

#The form 1:10 generates the integers from 1 to 10.

1:10

#Import CSV File to R

mydata <- read.csv("G:/Data Science/Data Science/DATASETS/binary.csv", header=TRUE)

# Install and Load Packages

install.packages("sas7bdat")

library("sas7bdat")

# Save data in CSV format

write.csv(mydata, "binary.csv")

# Save data in R

save.image("mydata.RData")

#To load RData

load("mydata.RData") 

# To tell R which data set to use

attach(mydata)
