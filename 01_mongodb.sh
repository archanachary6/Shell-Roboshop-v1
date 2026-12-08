#!/bin/bash
user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"

R="\e[31m"
G="\e[32m"
B="\e[34m"
N="\e[0m"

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
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Mongo repo file copied"

dnf install mongodb-org -y &>> $logs_file
validate $? "MongoDB installed"

systemctl enable mongod &>> $logs_file
validate $? "MongoDB service enabled" 

systemctl start mongod &>> $logs_file
validate $? "MongoDB service started"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf
validate $? "MongoDB configuration updated"

systemctl restart mongod
validate $? "MongoDB service restarted"





