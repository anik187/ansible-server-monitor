#!/usr/bin/env bash

instance_ids=($(aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" "Name=tag:env,Values=dev" \
  --query 'Reservations[].Instances[].InstanceId' \
  --output text))

counter=1
for id in "${instance_ids[@]}"; do
  name="web-$counter"
  aws ec2 create-tags \
    --resources "$id" \
    --tags Key=Name,Value="$name" Key=env,Value=dev 
  echo "naming instance $id to $name"
  ((counter++))
done
