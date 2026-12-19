# T-test

set.seed(100)
x <- rnorm(50, mean = 10, sd = 0.5)
t.test(x, mu=10)


# Wilcoxon Singed Rank Test

numeric_vector <- c(20, 29, 24, 19, 20, 22, 28, 23, 19, 19)
wilcox.test(numeric_vector, mu=20, conf.int = TRUE)


#Two Sample t-Test and Wilcoxon Rank Sum Test

x <- c(0.80, 0.83, 1.89, 1.04, 1.45, 1.38, 1.91, 1.64, 0.73, 1.46)
y <- c(1.15, 0.88, 0.90, 0.74, 1.21, 1.23, 1.26, 1.38, 1.47, 1.13)
wilcox.test(x, y, alternative = "g") 


t.test(1:10, y = c(11:20))


# Use paired = TRUE for 1-to-1 comparison of observations.
t.test(x, y, paired = TRUE) # when observations are paired, use 'paired' argument.
wilcox.test(x, y, paired = TRUE) # both x and y are assumed to have similar shapes



#Shapiro Test


shapiro.test(numeric_vector)

set.seed(101)

normdata = rnorm(100, mean = 5, sd = 1)

shapiro.test(normdata)


set.seed(100)
not_normaly_disb <- runif(100)  # uniform distribution.
shapiro.test(not_normaly_disb)


#  KS Test

# From different distributions

x <- rnorm(50)
y <- runif(50)
ks.test(x, y)

# For normal dist

x <- rnorm(50)
y <- rnorm(50)
ks.test(x, y)


# Fisher’s F-Test

var.test(x,y)
