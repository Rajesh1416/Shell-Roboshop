#!/bin/bash
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"
scriptdir=$PWD

set -euo pipefail
trap 'echo "there is an error in $LINENO, command is $BASH_COMMAND"' ERR
cd /var/log
touch practice.log
logpath="/var/log/practice.log"

userid=$(id -u)
if [ $userid -ne 0 ]; then
    echo -e " $R Error $N :: ;login with root access"
    exit 1
fi



dnf module disable nodejs -y &>>$logpath


dnf module enable nodejs:20 -y &>>$logpath


dnf install nodejs -y &>>$logpath



id roboshop &>>$logpath

if [ $? -ne 0 ];then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$logpath
    
else
    echo "user already exists"
fi 

mkdir -p /app


curl -o /tmp/catalogue.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip &>>$logpath


cd /app 

unzip -o /tmp/catalogue.zip &>>$logpath


cd /app 
npm install &>>$logpath



cp $scriptdir/catalogue.service /etc/systemd/system/catalogue.service

systemctl daemon-reload &>>$logpath


systemctl enable catalogue &>>$logpath


systemctl start catalogue &>>$logpath


cp $scriptdir/mongo.repo /etc/yum.repos.d/mongo.repo
dnf install mongodb-mongosh -y &>>$logpath



mongosh --host rrmongo.batmanreturns.online </app/db/master-data.js &>>$logpath