#Saving data file in R session
saveRDS(data, "logistic.rds")

getwd()

#Reading stored data from R session
mydata = readRDS("logistic.rds")
mydata


#Loading stored data from R session
load("C:\\logistic.rds", ex <- new.env())
ls(ex)


#Saving multiple objects in R session
save(mydata, data, file="1.RData")


#Saving everything in R session
save.image(file="1.RData")
