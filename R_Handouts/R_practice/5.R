
library(data.table)
mydata = fread("G:/Data Science/Data Science/DATASETS/sampledata.csv")
mydata
data("UCBAdmissions")

View(UCBAdmissions)

mydata <- read.csv("G:/Data Science/Data Science/DATASETS/sampledata.csv", header=TRUE)
mydata

mydata <- read.csv("G:/Data Science/Data Science/DATASETS/sampledata.csv", header=TRUE, na.strings=".")
mydata

mydata <- read.csv("G:/Data Science/Data Science/DATASETS/sampledata.csv", header=TRUE, na.strings=  c("A" , "B" ))
mydata


mydata <- read.table("G:/Data Science/Data Science/DATASETS/sampledata.txt")



#Reading Excel File
install.packages("readxl")

#Define path and sheet name in the code below
library(readxl)
read_excel("my-old-spreadsheet.xls")
read_excel("my-new-spreadsheet.xlsx")


# Specify sheet with a number or name
read_excel("my-spreadsheet.xls", sheet = "data")
read_excel("my-spreadsheet.xls", sheet = 2)


# If NAs are represented by something other than blank cells,
# set the na argument
read_excel("my-spreadsheet.xls", na = "NA")



#Reading SAS File
install.packages("haven")

#Define path in the code below
library("haven")
read_sas("G:/Data Science/Data Science/DATASETS/sampledata.csv")


#Reading SPSS File
install.packages("haven")

#Define path in the code below
library("haven")
read_spss("c:/mydat")


# Load Data from R
load("mydat.RData")
