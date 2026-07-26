#!/usr/bin/env bash

distro=$(cat /etc/os-release | awk -F "=" '$1 == "ID" {print $2}')

if [[ "$distro"=="ubuntu"]]; then
	sudo apt update --yes && sudo apt upgrade --yes
	sudo apt install software-properties-common
	sudo add-apt-repository --yes --update ppa:ansible/ansible
	sudo apt install ansible unzip --yes
	curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
	unzip awscliv2.zip
	sudo ./aws/install
	rm awscliv2.zip
	rm -rf aws
fi


