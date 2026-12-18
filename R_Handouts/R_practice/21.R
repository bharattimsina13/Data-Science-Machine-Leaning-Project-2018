#Create a sample data frame
set.seed(456)
mydata <- data.frame(a=letters[1:5], x=runif(5,10,50), y=sample(5), z=rnorm(5))
mydata

#R : Delete column by name
df = subset(mydata, select = -c(x,z) )
df

drop <- c("x","z")
df = mydata[,!(names(mydata) %in% drop)]
df

#R : Drop columns by column index numbers
df <- mydata[ -c(1,3:4) ]
df

#R : Keep column by name
keeps <- c("x","z")
df = mydata[keeps]
df

df = subset(mydata, select = c(x,z))
df


#Keep columns by column index number
df <- mydata[c(2,4)]
df

#Keep or Delete columns with dplyr package
install.packages("dplyr")

#1. How to delete first, third and fourth column
library(dplyr)
mydata2 = select(mydata, -1, -3:-4)
mydata2

#2. How to delete columns a, x and y
mydata2 = select(mydata, -a, -x, -y)
mydata2 = select(mydata, -c(a, x, y))
mydata2 = select(mydata, -a:-y)
mydata2

#3. How to keep columns a, y and z
mydata2 = select(mydata, a, y:z)
mydata2

#Keep / Drop Columns by Name Patternmydata = read.table(text="

mydata = read.table(text="INC_A SAC_A INC_B ASD_A2 1 5 123 4 2 13", header=TRUE)
mydata

#Keeping columns whose name starts with "INC"
mydata1 = mydata[,grepl("^INC",names(mydata))]
mydata1

#Dropping columns whose name starts with "INC"
mydata2 = mydata[,!grepl("^INC",names(mydata))]
mydata2

#Keeping columns whose name contain "_A" at the end
mydata12 = mydata[,grepl("_A$",names(mydata))]
mydata12

#Dropping columns whose name contain "_A" at the end
mydata22 = mydata[,!grepl("_A$",names(mydata))]
mydata22

#Keeping columns whose name contain the letter "S"
mydata32 = mydata[,grepl("*S",names(mydata))]
mydata32

#Dropping columns whose name contain the letter "S"
mydata33 = mydata[,!grepl("*S",names(mydata))]
mydata33

#R Function : Keep / Drop Column Function
KeepDrop = function(data=df,cols="var",newdata=df2,drop=1) {
  # Double Quote Output Dataset Name
  t = deparse(substitute(newdata))
  
  # Drop Columns
  if(drop == 1){
    newdata = data [ , !(names(data) %in% scan(textConnection(cols), what="", sep=" "))]}
  
  # Keep Columns
  else {
    newdata = data [ , names(data) %in% scan(textConnection(cols), what="", sep=" ")]}
  assign(t, newdata, .GlobalEnv)

}

KeepDrop(data=mydata,cols="a x", newdata=dt, drop=0)

KeepDrop(data=mydata,cols="a x", newdata=dt, drop=1)
