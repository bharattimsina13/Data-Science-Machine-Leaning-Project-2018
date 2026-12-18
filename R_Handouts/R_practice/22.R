#JOINING AND MERGING IN R
#Table I : DF1
df1 <- data.frame(ID = c(1, 2, 3, 4, 5),
                  w = c('a', 'b', 'c', 'd', 'e'),
                  x = c(1, 1, 0, 0, 1),
                  y=rnorm(5),
                  z=letters[1:5])
df1


#Table II : DF2
df2 <- data.frame(ID = c(1, 7, 3, 6, 8),
                  a = c('z', 'b', 'k', 'd', 'l'),
                  b = c(1, 2, 3, 0, 4),
                  c =rnorm(5),
                  d =letters[2:6])
df2


#Inner Join
df3 = merge(df1, df2, by ="ID")
df3

df3 = merge(df1, df2, by.x ="ID", by.y="ID")
df3

#Left Join
df4 = merge(df1, df2, by ="ID", all.x = TRUE)
df4


#Right Join
df5 = merge(df1, df2, by ="ID", all.y = TRUE)
df5


#Full (Outer) Join
df6 = merge(df1, df2, by ="ID", all = TRUE)
df6


#Cross Join
df7 = merge(df1, df2, by = NULL)
df7

#With SQL Joins
library(sqldf)
library(gsubfn)
library(proto)
library(RSQLite)

df9 = sqldf('select df1.*, df2.* from df1 left join df2 on df1.ID = df2.ID')
df9
