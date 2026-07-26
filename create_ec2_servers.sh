#!/usr/bin/env bash

set -e

create_ansible_master_server() {
  aws ec2 run-instances \
    --image-id  ami-0199ac7c9fbf9ed83 \
    --instance-type t3.micro \
    --key-name ansible_master \
    --security-group-ids sg-00cda168b0aea3b11 \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Ansible_Master}]' \
    --output off
}

create_ansible_worker_server() {

    aws ec2 run-instances \
      --image-id  ami-0199ac7c9fbf9ed83 \
      --instance-type t3.micro \
      --key-name ansible_worker_server \
      --security-group-ids sg-023ce26fd01a93e3e \
      --tag-specifications 'ResourceType=instance,Tags=[{Key=env,Value=dev}]' \
      --count 4 \
      --output off
}

if [[ $# == 1 ]]; then
  case "$1" in
    --worker) 
                create_ansible_worker_server
                echo "worker servers are created !!"
                ;;
    --master)
                create_ansible_master_server 
                echo "master server is created !!"
                ;;
           *)
                echo "invalid input!! only options are --master and --worker" >&2
                exit 1
                ;;
  esac
fi


