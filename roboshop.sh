#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
security_group="sg-0b1666e5bae5eb222"
zoneid="Z05565552ERJ1PVRPO2OX"
DNS="batmanreturns.online"


for instance in $@
do
    InstanceID=$(aws ec2 run-instances --image-id $ami_id --instance-type t3.micro --security-group-ids $security_group --count 1 --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=$instance}]' --query "Instances[0].InstanceId" --output text)
    if [ $instance != "frontend" ]; then
        ip=$(aws ec2 describe-instances --instance-ids $InstanceID --query 'Reservations[0].Instances[0].PrivateIpAddress' --output text)
        Record="$instance.$DNS"
    else
        ip=$(aws ec2 describe-instances --instance-ids $InstanceID --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
        Record="$DNS"
    fi

    echo "$instance:: $ip"

   
aws route53 change-resource-record-sets \
    --hosted-zone-id "$zoneid" \
    --change-batch '{
        "Comment": "Updating record set",
        "Changes": [
            {
                "Action": "UPSERT",
                "ResourceRecordSet": {
                    "Name": "'"$RECORD"'",
                    "Type": "A",
                    "TTL": 300,
                    "ResourceRecords": [
                        {
                            "Value": "'"$IP"'"
                        }
                    ]
                }
            }
        ]
    }'

done