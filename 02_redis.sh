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

timestamp(){
    date +"%F %T"
    }
mkdir -p $logs_folder
echo "Script started execution $(date +"%F %T")" &>> $logs_file
validate(){
    if [ $1 -ne 0 ]; then
        echo -e "Timestamp ERROR: $(timestamp) - ${R}${2}..failed${N}" | tee -a $logs_file
        exit 1
    else
        echo -e "Timestamp INFO: $(timestamp) - ${G}${2}..success${N}" | tee -a $logs_file
    fi
}


echo "Script started execution $timestamp" &>> $logs_file
dnf module disable redis -y
dnf module enable redis:7 -y
dnf install redis -y
validate $? "Redis installed"

sed -i -e 's/^bind 127.0.0.1/bind 0.0.0.0/' -e 's/^protected-mode yes/protected-mode no/' /etc/redis/redis.conf
validate $? "Redis configuration updated"

systemctl enable redis
systemctl start redis
validate $? "Redis service started"
