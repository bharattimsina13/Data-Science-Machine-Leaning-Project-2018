#HOW TO USE INDEXING OPERATORS IN LIST IN R
#Examples
dat <- list( str='R', vec=c(1,2,3), bool=TRUE )
a = dat["str"]
class(a)
dat


#Result : "list".  a is a list.
b = dat[["str"]]
class(b)

#Result : "character". b is a character vector.
c = dat$str
class(b)


#How to extract a list of list
dat1[[c("Bal02","ivtable")]]
dat1$Bal02$ivtable
