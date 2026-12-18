#1. Convert object into character type
Y = as.character(25)
class(Y)


#2. Check the character type
x = "I love R Programming"
is.character(x)

#3. Concatenate Strings

#Example 1
x = "Deepanshu"
y ="Bhalla"
paste(x, y)

paste(x, y, sep = ",") 


#Example 2 : To create column names from x1 through x10
paste("x", seq(1,10), sep = "")


#Example 3 : Use of 'Collapse' keyword
paste("x", seq(1,10), sep="", collapse=",")


#4. String Formatting
#Sprintf Function Syntax
x = 0.25
sprintf("%.0f%%",x*100)

#Other Examples
a = seq(1, 5)
sprintf("x%03d", a)

sprintf("%s has %d rupees", "Ram", 500)


#5. Extract or replace substrings
x = "abcdef"
substr(x, 1, 3)

#Replace Substring - substr(x, starting position, end position) = Value
substr(x, 1, 2) = "11"

#6. String Length
x = "I love R Programming"
nchar(x)

#7. Replace the first match of the string
sub("okay", "fine", "She is okay.")


cols = c("x1", "x2", "x3")
sub("x", "Year", cols)


#8. Extract Word from a String
#Word Function Syntax (Library : stringr)

#Example
x = "I love R Programming"
library(stringr)
word(x, 4,sep = " ")


#Extract Last Word
x = "I love R Programming"
library(stringr)
word(x, -1,sep = " ")

#9. Convert Character to Uppercase / Lowercase /Propercase
#Examples
x = "I love R Programming"
tolower(x)


toupper(x)

library(stringr)
str_to_title(x)


#10. Remove Leading and Trailing Spaces
a = " Deepanshu Bhalla "
trimws(a)


x= " deepanshu bhalla "
library(stringr)
str_trim(x)


#11. Converting Multiple Spaces to a Single Space
x= "deepanshu    bhalla"
library(qdap)
Trim(clean(x))


#12. Repeat the character N times
strrep("A",3)


#13. Find String in a Character Variable
x = c("Aon Hewitt", "Aon Risk", "Hewitt", "Google")
library(stringr)
str_detect(x,"Aon")

#14. Splitting a Character Vector
x = c("I love R Programming")
strsplit(x, " ")

#15. Selecting Multiple Values
x = sample(LETTERS,100, replace = TRUE)
x[x %in% c("A","B","C")]


#16. Pattern Matching
x = c("Deepanshu", "Dave", "Sandy", "drahim", "Jades")
x

# Keeping characters starts with the letter 'D'
x[grepl("^D",x)]

x[grepl("(?i)^d",x)]

#Keeping characters do not start with the letter 'D'
x[!grepl("(?i)^d",x)]


#Keeping characters end with 'S'
x[grepl("s$",x)]

#Keeping characters contain "S"
x[grepl("(?i)*s",x)]
