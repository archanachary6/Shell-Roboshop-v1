#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
intance_type="t3.micro"
domain_name="archana.store"
hosted_zone_id="Z02621991E99S0DWRPIJY"

echo "Create instance "

user_id=$(id -u)
logs_folder="/var/log/Shell-scripting"
logs_file="${logs_folder}/${0}.log"

R="\e[31m"
G="\e[32m"
B="\e[34m"
N="\e[0m"
:<< '
if [ $user_id -ne 0 ]; then
    echo "Please run this on sudo access"
    exit1
fi
mkdir -p $logs_folder
echo "Script started execution $(date +"%F %T")" &>> $logs_file
validate(){
    if [ $1 -ne 0 ]; then
        echo -e "${R}${2}..failed${N}" | tee -a $logs_file
        exit 1
    else
        echo -e "${G}${2}..success${N}" | tee -a $logs_file
    fi
} '
for instance in $@
do 

    echo "Creating instance : $instance "

instance_id=$(aws ec2 run-instances \
        --image-id $ami_id \
        --instance-type $instance_type \
        --security-groups "roboshop-common" "roboshop-$instance" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=roboshop-$instance}]" \
        --query "Instances[0].InstanceId" \
        --output text
        )  
echo "instance ID : $instance_id "
done
#echo "Script completed execution $(date +"%F %T")" &>> $logs_file
