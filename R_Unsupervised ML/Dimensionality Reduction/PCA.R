View(iris)

install.packages("psych", "dplyr", "ggplot2")
library(psych)


# Loading data
pcdat<-iris[,-c(5)]
summary(pcdat)
describe(pcdat)

# log transform 
log.ir <- log(iris[, 1:4])
ir.species <- iris[, 5]

log.ir
ir.species
# apply PCA - scale. = TRUE is highly 
# advisable, but default is FALSE. 

#scale(log.ir, center = T)
ir.pca <- prcomp(log.ir,
                 center = TRUE,
                 scale. = TRUE)

print(ir.pca)
attributes(ir.pca)

library(ggplot2)
# plot method
plot(ir.pca)

summary(ir.pca)

# Predict PCs
predict(ir.pca, 
        newdata=tail(log.ir, 2))


