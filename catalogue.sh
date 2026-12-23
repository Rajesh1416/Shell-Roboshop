#!/bin/bash
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
scriptdir=$PWD
cd /var/log
touch practice.log
logpath="/var/log/practice.log"

userid=$(id -u)
if [ $userid -ne 0 ]; then
    echo -e " $R Error $N :: ;login with root access"
    exit 1
fi

validate(){
    if [ $1 -ne 0 ]; then
        echo -e "$2 is $R failure $N" | tee -a $logpath
         exit 1
    else
        echo -e  "$2 is $G success $N "| tee -a $logpath
    fi
}


dnf module disable nodejs -y &>>$logpath
validate $? "Disable nodejs"

dnf module enable nodejs:20 -y &>>$logpath
validate $? "enable nodejs 20"

dnf install nodejs -y &>>$logpath
validate $? "install nodejs"


id roboshop &>>$logpath

if [ $? -ne 0 ];then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$logpath
    validate $? "creating user"
else
    echo "user already exists"
fi 

mkdir -p /app
validate $? "creating app path"

curl -o /tmp/catalogue.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip &>>$logpath
validate $? "dowload code in temp path"

cd /app 

unzip -o /tmp/catalogue.zip &>>$logpath
validate $? "code unzip"

cd /app 
npm install &>>$logpath
validate $? "Install dependencies"


cp $scriptdir/catalogue.service /etc/systemd/system/catalogue.service

systemctl daemon-reload &>>$logpath
validate $? "daemon reload"

systemctl enable catalogue &>>$logpath
validate $? "enable catalogue"

systemctl start catalogue &>>$logpath
validate $? "start catalogue"

cp $scriptdir/mongo.repo /etc/yum.repos.d/mongo.repo
dnf install mongodb-mongosh -y &>>$logpath
validate $? "install mongodb"


mongosh --host rrmongo.batmanreturns.online </app/db/master-data.js &>>$logpath
validate $? "Adding data"