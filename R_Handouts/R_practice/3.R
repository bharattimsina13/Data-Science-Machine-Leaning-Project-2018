#numeric vector
x <- c(1,2,3,4,5,6)
x


#character vector
State <- c("DL", "MU", "NY", "DL", "NY", "MU")
state

#convert a coloumn x to numeric
data$x = as.numeric(data$x)


#Convert a column "x" to factor
data$x = as.factor(data$x)


x<-c(1,2,3,4,5)
y<-c(2,3,4,2,5)
z<-c(2,4,6,3,5)
mymatrix<-cbind(x,y,z)
mymatrix


x<-c(1,2,3,4,5)
y<-c(2,3,4,2,5)
z<-c(2,4,6,3,5)
gender<-c("m","f","m","m","f")
mydata<-data.frame(x,y,z,gender)
mydata

#list
mylist<-list(x,y,z,genter,mydata)
mylist



# Rename column where names is "Sepal.Length"
names(load)[names(load) == "user_placements"] <- "student_name"
names(load)[names(load) == "user_infrastructure"] <- "user_placement"
names(load)[names(load) == "user_faculty"] <- "user_infra"
names(load)[names(load) == "user_others"] <- "user_faculty"