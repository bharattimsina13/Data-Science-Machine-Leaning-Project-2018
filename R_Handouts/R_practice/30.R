#SEND EMAIL FROM R
#R Code : Send Email from R
library(mailR)
send.mail(from="sandy.david@gmail.com",
          to="deepanshu.bhalla@outlook.com",
          subject="Test Email",
          body="PFA the desired document",
          html=T,
          smtp=list(host.name = "smtp.gmail.com",
                    port = 465,
                    user.name = "sandy.david@gmail.com",
                    passwd = "xxxxxxxxx",
                    ssl = T),
          authenticate=T,
          attach.files="C:\\Users\\Deepanshu\\Downloads\\Nature of Expenses.xls")


#You can add multiple recipients including the following code.
to = c("Recipient 1 <recipient1@gmail.com>", "recipient2@gmail.com")
cc = c("CC Recipient <cc.recipient@gmail.com>")
bcc = c("BCC Recipient <bcc.recipient@gmail.com>")

