install.packages("dplyr")
library(dplyr)


#How to load Data
mydata = read.csv("G:/Data Science/Data Science/DATASETS/LungCapData.csv")
mydata

# Selecting Random N Rows
sample_n(mydata,1)

#Selecting Random Fraction of Rows
sample_frac(mydata,0.1)

#Remove Duplicate Rows based on all the variables (Complete Row)
x1 = distinct(mydata)
x1

#Remove Duplicate Rows based on a variable
x2 = distinct(mydata, Index, .keep_all= TRUE)
x2

#Remove Duplicates Rows based on multiple variables
x2 = distinct(mydata, Index, Y2010, .keep_all= TRUE)
x2


#Selecting Variables (or Columns)
mydata2 = select(mydata, Index, State:Y2008)
mydata2

#Dropping Variables
mydata = select(mydata, -Index, -State)
mydata

mydata = select(mydata, -c(Index,State))
mydata

#Selecting or Dropping Variables starts with 'Y'
mydata3 = select(mydata, starts_with("Y"))
mydata3

mydata33 = select(mydata, -starts_with("Y"))
mydata33

# Selecting Variables contain 'I' in their names
mydata4 = select(mydata, contains("I"))
mydata4

#Reorder Variables
mydata5 = select(mydata, State, everything())

#Rename Variables
mydata6 = rename(mydata, Age1=Age)
mydata6


#Filter Rows
mydata7 = filter(mydata, Age == "A")
mydata7

#Multiple Selection Criteria
mydata7 = filter(mydata6, Age %in% c("A", "C"))
mydata7

#'AND' Condition in Selection Criteria
mydata8 = filter(mydata, Age %in% c("A", "C") & LungCap >= 6)
mydata8

#'OR' Condition in Selection Criteria
mydata9 = filter(mydata, Age %in% c("A", "C") | Age >= 130)

#NOT Condition
mydata10 = filter(mydata, !Age %in% c("A", "C"))
mydata10

#CONTAINS Condition
mydata10 = filter(mydata, grepl("Ar", State))

#Summarize selected variables
summarise(mydata, Y2015_mean = mean(Y2015), 
          Y2015_median=median(Y2015))

#Summarize Multiple Variables
summarise_at(mydata, vars(Y2005, Y2006), funs(n(), mean, median))


#Summarize with Custom Functions
summarise_at(mydata, vars(Y2011, Y2012),
             funs(n(),
                  missing = sum(is.na(.)), 
                  mean(., na.rm = TRUE), 
                  median(.,na.rm = TRUE)))


#Summarize all Numeric Variables
summarise_if(mydata, is.numeric, funs(n(),mean,median))

numdata = mydata[sapply(mydata,is.numeric)]
numdata

summarise_all(numdata, funs(n(),mean,median))

#Summarize Factor Variable
summarise_all(mydata["Index"], 
              funs(nlevels(.), 
                   nmiss=sum(is.na(.))))


#Sort Data by Multiple Variables
arrange(mydata, Index, Y2011)

arrange(mydata, desc(Index), Y2011)

# Summarise Data by Categorical Variable
t = summarise_at(group_by(mydata, Index),
                 vars(Y2011, Y2012), funs(n(), 
                                          mean(., na.rm = TRUE)))


t = mydata %>% group_by(Index) %>%
  summarise_at(vars(Y2011:Y2015), funs(n(), mean(., na.rm = TRUE)))


#Filter Data within a Categorical Variable
t = mydata %>% filter(Index %in% c("A", "C","I")) %>% group_by(Index) %>%
  do(head( . , 2)).

# Selecting 3rd Maximum Value by Categorical Variable
t = mydata %>% select(Index, Y2015) %>%
  filter(Index %in% c("A", "C","I")) %>%
  group_by(Index) %>%
  do(arrange(.,desc(Y2015))) %>%  slice(3)

#Summarize, Group and Sort Together 
t = mydata %>%
  group_by(Index)%>%
  summarise(Mean_2014 = mean(Y2014, na.rm=TRUE),
            Mean_2015 = mean(Y2015, na.rm=TRUE)) %>%
  arrange(desc(Mean_2015))

#Create a new variable
mydata1 = mutate(mydata, change=Y2015/Y2014)


#Multiply all the variables by 1000
mydata11 = mutate_all(mydata, funs("new" = .* 1000))
mydata1

# Calculate Rank for Variables
mydata12 = mutate_at(mydata, vars(Y2008:Y2010), 
                     funs(Rank=min_rank(.)))

mydata13 = mutate_at(mydata, vars(Y2008:Y2010), 
                     funs(Rank=min_rank(desc(.))))

# Select State that generated highest income among the variable 'Index'
out = mydata %>% group_by(Index) %>% filter(min_rank(desc(Y2015)) == 1) %>%
  select(Index, State, Y2015)


#Cumulative Income of 'Index' variable
out2 = mydata %>% group_by(Index) %>% mutate(Total=cumsum(Y2015)) %>%
  select(Index, Y2015, Total)


#Common rows in both the tables
df3 = inner_join(df1, df2, by = "ID")

inner_join(df1, df2, by = c("ID"="ID1"))


#Applying LEFT JOIN
left_join(df1, df2, by = "ID")

# Applying INTERSECT
mtcars$model <- rownames(mtcars)
first <- mtcars[1:20, ]
second <- mtcars[10:32, ]

intersect(first, second)

# Applying UNION
x=data.frame(ID = 1:6, ID1= 1:6)
y=data.frame(ID = 1:6,  ID1 = 1:6)
union(x,y)
union_all(x,y)

# Rows appear in one table but not in other table
setdiff(first, second)

# IF ELSE Statement
if_else(condition, true, false, missing = NULL)

#Nested IF ELSE
mydf =data.frame(x = c(1:5,NA))
mydf %>% mutate(newvar= if_else(is.na(x),"I am missing",
                                if_else(x==1,"I am one",
                                        if_else(x==2,"I am two",
                                                if_else(x==3,"I am three","Others")))))

#Apply ROW WISE Operation 
df = mydata %>%
  rowwise() %>% mutate(Max= max(Y2012,Y2013,Y2014,Y2015)) %>%
  select(Y2012:Y2015,Max)

# Combine Data Frames
df1=data.frame(ID = 1:6,  x=letters[1:6])
df2=data.frame(ID = 7:12, x=letters[7:12])
df1
df2

xy = bind_rows(df1,df2)


xy = rbind(df1,df2)

xy = cbind(x,y)
xy

#Calculate Percentile Values
mydata %>% group_by(Index) %>%
  summarise(Pecentile_25=quantile(Y2015, probs=0.25),
            Pecentile_50=quantile(Y2015, probs=0.5),
            Pecentile_75=quantile(Y2015, probs=0.75),
            Pecentile_99=quantile(Y2015, probs=0.99))
x= data.frame(N= 1:10)
x
x = mutate(x, pos = ntile(x$N,5))

#Automate Model Building
length(unique(mtcars$cyl))


# Select only numeric columns
mydata2 = select_if(mydata, is.numeric)
mydata2

mydata3 = select_if(mydata, is.factor)
mydata3

#Number of levels in factor variables
summarise_if(mydata, is.factor, funs(nlevels(.)))

#Multiply by 1000 to numeric variables
mydata11 = mutate_if(mydata, is.numeric, funs("new" = .* 1000))
mydata11

# Convert value to NA
k <- c("a", "b", "", "d")
na_if(k, "")

