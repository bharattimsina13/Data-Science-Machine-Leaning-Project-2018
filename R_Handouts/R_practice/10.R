#Replacing / Recoding values
#Create Dummy Data
mydata = data.frame(State = ifelse(sign(rnorm(25))==-1,'Delhi','Goa'), Q1= sample(1:25))
mydata


mydata$Q1[mydata$Q1==1] <- 6 


mydata$State = as.character(mydata$State)
mydata$State
mydata$State[mydata$State=='Delhi'] <- 'Mumbai'


mydata[mydata == 2 | mydata == 3] <- NA


# Install the car package
install.packages("car")

# Load the car package
library("car")

# Recode 1 to 6
mydata$Q1 <- recode(mydata$Q1, "1=6")


#Recoding a given range
# Recoding 1 through 4 to 0 and 5 and 6 to 1
mydata$Q1 <- recode(mydata$Q1, "1:4=0; 5:6=1")


#You don't need to specify lowest and highest value of a range.
# Recoding lowest value through 4 to 0 and 5 to highest value to 1
mydata$Q1 <- recode(mydata$Q1, "lo:4=0; hi:5=1")


#Recoding to a new column
# Create a new column called Ques1
mydata$Ques1<- recode(mydata$Q1, "1:4=0; 5:6=1")

#How to use IF ELSE Statement
samples = data.frame(x =c(rep(1:10)), y=letters[1:10])
samples

samples$t1 = ifelse(samples$x>6,2,1)
samples$t1

#How to use AND Condition
samples$t3 = ifelse(samples$x>1 & samples$y=="b" ,2,1)
samples$t3

#How to use NESTED IF ELSE Statement 
samples$t4 = ifelse(samples$x>=1 & samples$x<=4,1,
                    ifelse(samples$x>=5 & samples$x<=7,2,3))
samples$t4

#Renaming variables
# Install the plyr package
install.packages("dplyr")

# Load the plyr package
library(dplyr)

# Rename Q1 variable to var1
mydata <- rename(mydata, var1 = Q1)
mydata

#Keeping and Dropping Variables
mydata1 <- mydata[1:2]

mydata1 <- mydata[c(1,3:4)]

#Deleting a particular column (Fifth column)
mydata [-5] 

#Dropping Q3 variable
mydata$Q3 <- NULL
mydata$Q3

#Deleting multiple columns
mydata [-(3:4) ]

#Dropping multiple variables by their names
df = subset(mydata, select = -c(x,z) )
df

#Subset data (Selecting Observations)
#Create Sample Data
mydata = data.frame(Name = ifelse(sign(rnorm(25))==-1,'ABC','DEF'), 
                    age = sample(1:25))
mydata

#Selecting first 10 observations
newdata <- mydata[1:10,]
newdata

#Selecting values wherein age is equal to 3
mydata<-subset(mydata, age==3)
mydata

#Copy data into a new data frame called 'newdata'
newdata<-subset(mydata, age==3)
newdata

#Conditional Statement (AND) while selecting observations
newdata<-subset(mydata, Name=="ABC" & age==3)
newdata

#Conditional Statement (OR) while selecting observations
newdata<-subset(mydata, Name=="ABC" | age==3)
newdata

#Greater than or less than expression
newdata<-subset(mydata, age>=3)
newdata

#Keeping only missing records
newdata<-subset(mydata, is.na(age))
newdata

#Keeping only non-missing records
newdata<-subset(mydata, !is.na(age))
newdata


#Sorting
#Sorting a vector
x= sample(1:50)
x = sort(x, decreasing = TRUE)
x

#Sorting a data frame
mydata = data.frame(Gender = ifelse(sign(rnorm(25))==-1,'F','M'),
                    SAT= sample(1:25))
mydata

mydata.sorted <- mydata[order(mydata$Gender),]
mydata.sorted

mydata.sorted1 <- mydata[order(mydata$Gender, -mydata$SAT),]
mydata.sorted1

#Value labeling
#Use factor() for nominal data
mydata$Gender <- factor(mydata$Gender,
                        levels = c(1,2), 
                        labels = c("male", "female"))
mydata$Gender

#Use ordered() for ordinal data
mydata$var2 <- ordered(mydata$var2,
                       levels = c(1,2,3,4),
                       labels = c("Strongly agree", "Somewhat agree", "Somewhat disagree", "Strongly disagree"))
mydata$var2

#Dealing with missing data
#Number of missing values in a variable
colSums(is.na(mydata))

#Number of missing values in a row
rowSums(is.na(mydata))

#List rows of data that have missing values
mydata[!complete.cases(mydata),]


#Creating a new dataset without missing data
mydata1 <- na.omit(mydata)
mydata1

#Convert a value to missing
mydata[mydata$Q1==999,"Q1"] <- NA 


#Aggregate by group
samples = data.frame(x =c(rep(1:10)), y=round((rnorm(10))))
mydata <- aggregate(x~y, samples, mean, na.rm = TRUE)
samples
mydata

#Merging (Matching)
mydata <- merge(mydata1, mydata2, by=c("ID"))

# Removing Duplicates
data = read.table(text="
                  X Y Z
                  6 5 0
                  6 5 0
                  6 1 5
                  8 5 3
                  1 NA 1
                  8 7 2
                  2 0 2", header=TRUE)
data

#[Equivalent to NODUP in SAS]
mydata1 <- unique(data)
mydata1

#[Equivalent to NODUPKEY in SAS]
mydata2 <- subset(data, !duplicated(data[,"Y"]))
mydata2


#Combining Columns and Rows 
newdata <- cbind(A, B)

newdata <- rbind(A, B)

#Combining Rows when different set of columns
#If not installed
install.packages("gtools")
library(gtools)
mydata <- smartbind(mydata1, mydata2)
