# ============================================================
# MARKET BASKET ANALYSIS
# Association rule mining with the arules package
#
# Expected input CSV structure:
#   ID        = transaction or customer/basket identifier
#   Products  = one product per row, associated with the ID
#
# Example:
#   ID,Products
#   1001,Bread
#   1001,Butter
#   1002,Eggs
#   1002,Bread
#
# Each ID may appear on multiple rows when a transaction contains
# multiple products.
# ============================================================


# 1. Install and load required packages -------------------------

required_packages <- c("arules", "arulesViz")

for (pkg in required_packages) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    install.packages(pkg)
  }
}

library(arules)
library(arulesViz)


# 2. Import the data --------------------------------------------

# Select the MBA.csv file when the file browser opens.
mydata <- read.csv(
  file = file.choose(),
  stringsAsFactors = FALSE,
  strip.white = TRUE
)

# Check the first 10 rows and the structure of the data.
head(mydata, n = 10)
str(mydata)

# Confirm that the required columns exist.
required_columns <- c("ID", "Products")

if (!all(required_columns %in% names(mydata))) {
  stop("The CSV file must contain columns named 'ID' and 'Products'.")
}

# Remove rows with missing transaction IDs or product names.
mydata <- mydata[
  !is.na(mydata$ID) &
    !is.na(mydata$Products) &
    trimws(mydata$Products) != "",
]

# Convert identifiers and product names to character values.
mydata$ID <- as.character(mydata$ID)
mydata$Products <- trimws(as.character(mydata$Products))


# 3. Convert the data into transactions -------------------------

# Group products by transaction ID.
transaction_list <- split(mydata$Products, mydata$ID)

# Remove duplicate products within the same transaction.
transaction_list <- lapply(transaction_list, unique)

# Convert the list into an arules transactions object.
transactions <- as(transaction_list, "transactions")

# Review the transaction data.
summary(transactions)
inspect(head(transactions, 10))


# 4. Identify the most frequent products ------------------------

# Relative frequency (support) of each individual product.
product_frequency <- itemFrequency(
  transactions,
  type = "relative"
)

# Display the 10 most frequent products.
sort(product_frequency, decreasing = TRUE)[1:min(10, length(product_frequency))]

# Plot the 10 most frequent products.
itemFrequencyPlot(
  transactions,
  topN = 10,
  type = "relative",
  main = "Top 10 Products by Transaction Frequency"
)


# 5. Generate association rules using Apriori -------------------

# Minimum support = 0.5% of transactions.
# Minimum confidence = 80%.
# minlen = 2 requires at least two items across both sides.
rules <- apriori(
  data = transactions,
  parameter = list(
    support = 0.005,
    confidence = 0.80,
    minlen = 2
  ),
  control = list(verbose = TRUE)
)

# Alternative parameter examples:

# At least 3 items across the rule:
# rules_min3 <- apriori(
#   transactions,
#   parameter = list(support = 0.005, confidence = 0.80, minlen = 3)
# )

# No more than 4 items across the rule:
# rules_max4 <- apriori(
#   transactions,
#   parameter = list(support = 0.005, confidence = 0.80, maxlen = 4)
# )


# 6. Review and sort the rules ----------------------------------

summary(rules)

# Sort rules by lift, from highest to lowest.
rules <- sort(rules, by = "lift", decreasing = TRUE)

# Display the top 10 rules.
options(digits = 3)
inspect(head(rules, 10))

# Convert the rules to a data frame.
rules_df <- as(rules, "data.frame")


# 7. Filter rules for a particular product ----------------------

# Rules where Product H appears on the right-hand side (RHS).
# Replace "Product H" with an exact product name in your data.
rules_for_product_h <- subset(
  rules,
  subset = rhs %pin% "Product H"
)

inspect(head(sort(rules_for_product_h, by = "confidence",
                  decreasing = TRUE), 10))


# 8. Remove redundant rules -------------------------------------

# A rule can be redundant when a more specific rule has the same
# or lower lift than a more general rule.
#
# The following is the standard arules subset-matrix approach.
# It can require substantial memory when the number of rules is large.

if (length(rules) > 1) {
  subset_matrix <- is.subset(rules, rules)
  subset_matrix[lower.tri(subset_matrix, diag = TRUE)] <- NA

  redundant <- colSums(subset_matrix, na.rm = TRUE) >= 1
  rules_pruned <- rules[!redundant]
} else {
  rules_pruned <- rules
}

rules <- sort(rules_pruned, by = "lift", decreasing = TRUE)

# Review the pruned rules.
summary(rules)
inspect(head(rules, 10))

# Convert the final rules to a data frame.
rules_df <- as(rules, "data.frame")


# 9. Export the association rules -------------------------------

# Save the results in the current working directory.
write.csv(
  rules_df,
  file = "market_basket_rules.csv",
  row.names = FALSE
)

# Check the current working directory if you need to locate the file.
getwd()


# 10. Find products associated with a target product ------------

# A. What customers are likely to buy BEFORE / along with Product A?
# Product A is placed on the RHS. The rules identify products on the LHS
# associated with Product A.
rules_to_product_a <- apriori(
  data = transactions,
  parameter = list(support = 0.001, confidence = 0.80),
  appearance = list(default = "lhs", rhs = "Product A"),
  control = list(verbose = FALSE)
)

rules_to_product_a <- sort(
  rules_to_product_a,
  by = "confidence",
  decreasing = TRUE
)

inspect(head(rules_to_product_a, 5))


# B. What customers are likely to buy WITH / AFTER Product A?
# Product A is placed on the LHS. The rules identify products on the RHS
# associated with Product A.
rules_from_product_a <- apriori(
  data = transactions,
  parameter = list(support = 0.001, confidence = 0.80),
  appearance = list(default = "rhs", lhs = "Product A"),
  control = list(verbose = FALSE)
)

rules_from_product_a <- sort(
  rules_from_product_a,
  by = "confidence",
  decreasing = TRUE
)

inspect(head(rules_from_product_a, 5))


# 11. Optional: visualize association rules ---------------------

# Plot the top 20 rules by lift.
if (length(rules) > 0) {
  top_rules <- head(rules, 20)

  plot(
    top_rules,
    method = "graph",
    engine = "htmlwidget"
  )
}


# ============================================================
# INTERPRETING THE MAIN MEASURES
#
# Support(A) = transactions containing A / all transactions
#
# Confidence(A => B) = Support(A and B) / Support(A)
#
# Lift(A => B) = Confidence(A => B) / Support(B)
#
# Lift > 1: positive association.
# Lift = 1: no association beyond expected co-occurrence.
# Lift < 1: negative association.
#
# A lift of 1.25 means B is 25% more likely when A is present
# than it is overall. This is an association, not proof of causation.
# ============================================================
