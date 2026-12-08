#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"
domain_name="archana6.store"
hosted_zone_id="Z02621991E99S0DWRPIJY"

#!/bin/bash

ami_id="ami-0055977a6e828a4f4"
instance_type="t3.micro"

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
done

echo "Script completed execution $(date +"%F %T")"
