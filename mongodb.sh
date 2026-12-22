#!/bin/bash
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

cd /var/log
touch practice.log
logpath="/var/log/practice.log"

userid=$(id -u)
if [ $userid -ne 0 ]; then
    echo -e " $R Error $N :: ;login with root access"
    exit 1
fi

validate(){
    if [ $1 -eq 0 ]; then
        echo -e "$2 is $R failure $N" | tee -a $practice.log
    else
        echo -e  "$2 is $G success $N "| tee -a $practice.log
    fi
}
cd /root/Shell-Roboshop/
cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-org -y  &>>$practice.log
Validate $? "Installing mongodb"

systemctl enable mongod &>>$practice.log
systemctl start mongod &>>$practice.log
validate $? "enabele&start mongodb"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
validate $? "allowing remote access to db"

systemctl restart mongod &>>$practice.log
validate $? "restart mongo db"



