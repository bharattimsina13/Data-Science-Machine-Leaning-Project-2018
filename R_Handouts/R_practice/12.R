#How to Install and load data.table Package
install.packages("data.table") 
#load required library
library(data.table)


#Describe Data
nrow(mydata)
ncol(mydata)
names(mydata)
head(mydata)


mydata
#Selecting or Keeping Columns
dat1 = mydata[ , Smoke]

dat1 = mydata[ , .(origin)] 

dat1 = mydata[, c("origin"), with=FALSE]


#Keeping a column based on column position
dat2 =mydata[, 2, with=FALSE]

#Keeping Multiple Columns
dat3 = mydata[, .(origin, year, month, hour)]


#Keeping multiple columns based on column position
dat4 = mydata[, c(2:4), with=FALSE]

#Dropping a Column
dat5 = mydata[, !c("origin"), with=FALSE]

#Dropping Multiple Columns
dat6 = mydata[, !c("origin", "year", "month"), with=FALSE]

#Keeping variables that contain 'dep'
dat7 = mydata[,names(mydata) %like% "dep", with=FALSE]

#Rename Variables
setnames(mydata, c("dest"), c("Destination"))

setnames(mydata, c("dest","origin"), c("Destination", "origin.of.flight"))

#Subsetting Rows / Filtering
# Filter based on one variable
dat8 = mydata[origin == "JFK"]

#Select Multiple Values
dat9 = mydata[origin %in% c("JFK", "LGA")]

#Set Key
setkey(mydata, origin)

#Performance Comparison
system.time(mydata[origin %in% c("JFK", "LGA")])
system.time(mydata[c("JFK", "LGA")])

#Indexing Multiple Columns
setkey(mydata, origin, dest)


#Filtering while setting keys on Multiple Columns
# First key column 'origin' matches "JFK" and second key column 'dest' matches "MIA"
mydata[.("JFK", "MIA")]
#It is equivalent to the following code :
  mydata[origin == "JFK" & dest == "MIA"]
#To identify the column(s) indexed by
key(mydata)


#Sorting Data
mydata01 = setorder(mydata, origin)

#Sorting Data on descending order
mydata02 = setorder(mydata, -origin)

#Sorting Data based on multiple variables
mydata03 = setorder(mydata, origin, -carrier)

#Adding Columns (Calculation on rows)
mydata[, dep_sch:=dep_time - dep_delay]


#Adding Multiple Columns
mydata002 = mydata[, c("dep_sch","arr_sch"):=list(dep_time - dep_delay, 
                                                  arr_time - arr_delay)]
#Summarize or Aggregate Columns
mydata[, .(mean = mean(arr_delay, na.rm = TRUE),
           median = median(arr_delay, na.rm = TRUE),
           min = min(arr_delay, na.rm = TRUE),
           max = max(arr_delay, na.rm = TRUE))]

#Summarize Multiple Columns
mydata[, .(mean(arr_delay), mean(dep_delay))]

mydata[, lapply(.SD, mean), .SDcols = c("arr_delay", "dep_delay")]


#Summarize all numeric Columns
mydata[, lapply(.SD, mean)]

#Summarize with multiple statistics
mydata[, sapply(.SD, function(x) c(mean=mean(x), median=median(x)))]


#GROUP BY (Within Group Calculation)
mydata[, .(mean_arr_delay = mean(arr_delay, na.rm = TRUE)), by = origin]

#Use key column in a by operation
mydata[, .(mean_arr_delay = mean(arr_delay, na.rm = TRUE)), keyby = origin]

#Summarize multiple variables by group 'origin'
mydata[, .(mean(arr_delay, na.rm = TRUE), mean(dep_delay, na.rm = TRUE)), by = origin]


#Remove Duplicates
setkey(mydata, "carrier")
unique(mydata)


setkey(mydata, NULL)
unique(mydata)

#Extract values within a group
mydata[, .SD[1:2], by=carrier]

#Select LAST value from a group
mydata[, .SD[.N], by=carrier]

#SQL's RANK OVER PARTITION
dt = mydata[, rank:=frank(-distance,ties.method = "min"), by=carrier]


#Cumulative SUM by GROUP
dat = mydata[, cum:=cumsum(distance), by=carrier]

#Lag and Lead
DT <- data.table(A=1:5)
DT[ , X := shift(A, 1, type="lag")]
DT[ , Y := shift(A, 1, type="lead")]


#Between and LIKE Operator
DT = data.table(x=6:10)
DT[x %between% c(7,9)]

DT = data.table(Name=c("dep_time","dep_delay","arrival"), ID=c(2,3,4))
DT[Name %like% "dep"] 


#Merging / Joins
(dt1 <- data.table(A = letters[rep(1:3, 2)], X = 1:6, key = "A"))
(dt2 <- data.table(A = letters[rep(2:4, 2)], Y = 6:1, key = "A"))

#Inner Join
merge(dt1, dt2, by="A")


#Left Join
merge(dt1, dt2, by="A", all.x = TRUE)

#Right Join
merge(dt1, dt2, by="A", all.y = TRUE)

#Full Join
merge(dt1, dt2, all=TRUE)


#Convert a data.table to data.frame
setDF(mydata)

set.seed(123)
X = data.frame(A=sample(3, 10, TRUE),
               B=sample(letters[1:3], 10, TRUE))
x   

setDT(X, key = "A")



