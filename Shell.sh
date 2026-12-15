#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="archana6.store"
hosted_zone_id="Z02621991E99S0DWRPIJY"
for instance in "$@"
do
    echo "Creating instance: $instance"

    instance_id=$(aws ec2 run-instances \
        --image-id "$ami_id" \
        --instance-type "$instance_type" \
        --security-groups "roboshop-common" "roboshop-$instance" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=roboshop-$instance}]" \
        --query 'Instances[0].InstanceId' \
        --output text)
    if [ $? -ne 0 ] || [ -z "$instance_id" ] || [ "$instance_id" = "None" ]; then
        echo "ERROR: Failed to create $instance"
        exit 1
    fi
  
    echo "Successfully created $instance. ID: $instance_id"
     public_ip=$(aws ec2 describe-instances \
        --instance-ids "$instance_id" \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text)
    echo "Public IP of $instance: $public_ip"
 done

if [ "$instance" != "frontend" ]; then
   IP=$(aws ec2 describe-instances \
        --instance-ids "$instance_id" \
        --query 'Reservations[0].Instances[0].PrivateIpAddress' \
        --output text)
        r53_record="$instance.$domain_name"
        else
    IP=$(aws ec2 describe-instances \   
        --instance-ids "$instance_id" \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text)
    r53_record="$domain_name"
    
fi
#update r53 record
echo "$r53_record record is pointing to $IP"
      aws route53 change-resource-record-sets \
        --hosted-zone-id $hosted_zone_id \
        --change-batch '{
            "Changes": [
            {
                "Action": "UPSERT",
                "ResourceRecordSet": {
                "Name": "'$r53_record'",
                "Type": "A",
                "TTL": 1,
                "ResourceRecords": [{"Value": "'$IP'"}]
                }
            }
            ]
        }'
echo "Successfully updated $r53_record record to point to $IP"
echo "$instance instance created successfully and record updated in route53 ${r53_record} record"


echo "Script completed execution $(date +"%F %T")"
