#installing package
install.packages("ggplot2")
library(ggplot2)


# Considering the iris data.
# Creating a histogram
ggplot(data  = iris, aes( x = Sepal.Length)) + geom_histogram( )


ggplot(data  = iris, aes(x = Sepal.Length)) + geom_histogram(binwidth=1)
ggplot


#How to visualize various groups in histogram
ggplot(iris, aes(x=Sepal.Length, color=Species)) + geom_histogram(fill="white", bandwidth = 1)



#creating density plot
ggplot(iris, aes( x = Sepal.Length)) + geom_density( )


#How to show various groups in density plot
ggplot(iris, aes(x=Sepal.Length, color=Species)) + geom_density( )


ggplot(mpg, aes(x= class)) + geom_bar() 

ggplot(mpg, aes(x= class)) + geom_bar() + coord_flip()


