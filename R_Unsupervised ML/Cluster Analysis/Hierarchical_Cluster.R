data("iris")
View(iris)

summary(iris)
str(iris)

hireclust<-iris[,-c(5)]

plot(hireclust)

# Loading data

install.packages("clustertend")

library(clustertend)


# Compute Hopkins statistic for the dataset
set.seed(123)
hopkins(hireclust, n = nrow(hireclust)-1)

summary(hireclust)

cor(hireclust)


dim(hireclust)

scaledd <- scale(hireclust, center = T)

scaledd = data.frame(scaledd)

hist(scaledd$Sepal.Width)

summary(scaledd)


d1 <- dist(hireclust, method = "euclidean") # Euclidean distance matrix.


d <- dist(scaledd, method = "euclidean") # Euclidean distance matrix.

d2 <- dist(scaledd, method = "manhattan") 
d3 <- dist(hireclust, method = "manhattan") # Manhattan Distance

H.fit <- hclust(d1, method="ward.D2")
attributes(H.fit)
H.fit


plot(H.fit) # display dendogram
groups <- cutree(H.fit, k=3) # cut tree into 3 clusters
# draw dendogram with red borders around the 3 clusters
rect.hclust(H.fit, k=3, border="red") 

table(groups)

table(iris$Species)

table(iris$Species, groups)

boxplot(iris$Sepal.Width)