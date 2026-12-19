

vehicledat <- as.data.frame(vehicle)

head(vehicledat)

pairs(vehicledat[3:5])

# multiple linear regression

results <- lm(lc~lh+Mileage, vehicledat)

summary(results)


altrestults <- lm(lc~lh,vehicledat)
altrestults
summary(altrestults)

anova(results,altrestults)


# predict results (95% confidence)
predict(altrestults,data.frame(lh=10),interval="confidence")
