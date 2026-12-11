#!/bin/bash

ami_id="0055977a6e828a4f4"
security_group="sg-0b1666e5bae5eb222"


for instance in $@
do
    InstanceID=$(aws ec2 run-instances --image-id ami-0055977a6e828a4f4 --instance-type t3.micro --security-group-ids sg-0b1666e5bae5eb222 --count 1 --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=$instance}]' --query "Instances[0].InstanceId" --output text)
if [ $instance != "frontend"]; then
    ip=$(aws ec2 describe-instances --instance-ids i-0a982fe261405da73 --query 'Reservations[0].Instances[0].PrivateIpAddress' --output text)
else
    ip=$(aws ec2 describe-instances --instance-ids i-0a982fe261405da73 --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
fi

echo "$instance:: $IP"
done