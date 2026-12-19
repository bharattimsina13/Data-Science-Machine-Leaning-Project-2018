
install.packages("arules")

library(arules)
library(arulesViz)

#read.table(file.choose(), header = T)

load("C:/Users/Bal/Desktop/Course_Material/DataSets/titanic.raw.rdata")

mytitanic <- titanic.raw
View(mytitanic)

str(mytitanic)
# rm(mytitanic)
# mytitanic <- as.data.frame(Titanic)
summary(mytitanic)
#mytitanic = sort(mytitanic)
View(mytitanic)

head(mytitanic)

tail(mytitanic)

# find association rules with default settings
rules.all <- apriori(mytitanic)

summary(rules.all)

arules::inspect(rules.all)

#We then set rhs=c("Survived=No", "Survived=Yes") in appearance 
#to make sure that only "Survived=No" and "Survived=Yes" will appear in the rhs of rules.

install.packages("formatR")
library(formatR)

# reduce rules

rules <- apriori(mytitanic,parameter = list(minlen=2,supp=0.6))
arules::inspect(rules)
summary(rules)

# rules with rhs containing "Survived" only
#finding interesting rules 

rules <- apriori(mytitanic,parameter = list(minlen=2,supp=0.005, conf =0.8), appearance = list(rhs=c("Survived=No", "Survived=Yes"), default="lhs"), control = list(verbose=F))
summary(rules)
arules::inspect(rules)

rules.sorted <-sort(rules, by= "lift")
arules:: inspect(rules.sorted)

#Pruning Redundant Rules
#In the above result, rule 2 provides no extra knowledge in addition to rule 1, 
#since rules 1 tells us that all 2nd-class children survived. 
#Generally speaking, when a rule (such as rule 2) is a super rule of another rule 
#(such as rule 1) and the former has the same or a lower lift, 
#the former rule (rule 2) is considered to be redundant. 

## find redundant rules
subset.matrix <- is.subset(rules.sorted, rules.sorted)
subset.matrix[lower.tri(subset.matrix, diag = T)] <- F
redundant <- colSums(subset.matrix) >= 1
## which rules are redundant
which(redundant)


## remove redundant rules
rules.pruned <-rules.sorted[!redundant]
arules:: inspect(rules.pruned)
rules.pruned

#Visualizing Association Rules

install.packages("arulesViz")
library(arulesViz)

plot(rules)

plot(rules, method="graph", control=list(type="items"))


plot(rules, method="paracoord", control=list(reorder=TRUE))

plot(rules.pruned)
