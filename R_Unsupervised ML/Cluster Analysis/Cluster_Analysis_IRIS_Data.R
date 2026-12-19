# Cluster Analysis using IRIS dataset

View(iris)

data("iris")


#save.image(file="Iris_ex.RData")

summary(iris)

# Loading data
ClustIris<-iris[,-c(5)]
# iris$Species<- NULL

View(ClustIris)

plot(ClustIris)
# fviz_cluster(iris.stand) # scatter plot


# Assessing cluster tendency
install.packages("clustertend")
library(clustertend)

# Compute Hopkins statistic for the dataset
set.seed(123)
hopkins(ClustIris, n = nrow(ClustIris)-1)

rm(datacopy)

#Since the H value = 0.1627 which is far below the threshold 0.5, it is highly clusterable


table(iris$Species)

# Check 1st and last observations in the dataset

head(ClustIris)

tail(ClustIris)

summary(ClustIris)

# ClustIris$Species <- NULL

# standardize dataset

iris.stand <- scale(ClustIris,center = T)
summary(iris)

# define k= 3

cor(iris.stand)

iris.stand<- data.frame(iris.stand)

summary(iris.stand)

Resdata <- kmeans(iris.stand,3, iter.max = 10)
Resdata
attributes(Resdata)

attach(Resdata)

detach(Resdata)

# Cluster performance validation using Confusion matrix
table(iris$Species)

table(iris$Species, Resdata$cluster)
table(Resdata$cluster)


wssplot <- function(Resdata, nc=15, seed=1234){
  wss <- (nrow(Resdata)-1)*sum(apply(Resdata,2,var))
  for (i in 2:nc){
    set.seed(seed)
    wss[i] <- sum(kmeans(Resdata, centers=i)$withinss)}
  plot(1:nc, wss, type="b", xlab="Number of Clusters",
       ylab="Within groups sum of squares")}

wssplot(iris.stand, nc=7) 


