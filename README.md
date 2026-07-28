<p align="center">
  <img src="https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white" alt="Ansible"/>
  <img src="https://img.shields.io/badge/AWS_EC2-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white" alt="AWS EC2"/>
  <img src="https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black" alt="Linux"/>
  <img src="https://img.shields.io/badge/Shell_Script-121011?style=for-the-badge&logo=gnu-bash&logoColor=white" alt="Bash"/>
</p>

<h1 align="center">Server Monitoring &amp; Alert System</h1>

<p align="center">
  Fully automated AWS EC2 provisioning, server health monitoring, and HTML email alerting — powered by Ansible.
</p>

<p align="center">
  <img src="https://img.shields.io/github/issues-raw/your-repo/your-repo?style=flat-square"/>
  <img src="https://img.shields.io/github/license/your-repo/your-repo?style=flat-square"/>
</p>

---

## Overview

This project provides a complete infrastructure-as-code solution that:

- **Provisions** EC2 instances on AWS (master + worker nodes)
- **Configures** the Ansible control node with Ansible and AWS CLI
- **Discovers** worker nodes dynamically using the AWS EC2 inventory plugin
- **Monitors** CPU, RAM, and Disk usage in real-time
- **Alerts** via beautifully formatted HTML email reports with health indicators

---

## Architecture

```
┌──────────────────────────────────────────────────────┐
│                   Ansible Master                       │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ Provision   │→ │  Configure   │→ │  Tag &       │ │
│  │ EC2 Servers │  │  Master Node │  │  Inventory   │ │
│  └─────────────┘  └──────────────┘  └──────┬───────┘ │
│                                            │         │
│  ┌─────────────────────────────────────────┘         │
│  ▼                                                     │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ Deploy      │→ │  Collect     │→ │  Send HTML   │ │
│  │ sysstat     │  │  Metrics     │  │  Email Alert │ │
│  └─────────────┘  └──────────────┘  └──────────────┘ │
└──────────────────────────────────────────────────────┘
                            │
                            ▼
┌──────────────────────────────────────────────────────┐
│                   Worker Nodes (N)                     │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │ CPU Usage   │  │  RAM Usage   │  │  Disk Usage  │ │
│  │ (mpstat)    │  │  (free)      │  │  (df -h)     │ │
│  └─────────────┘  └──────────────┘  └──────────────┘ │
└──────────────────────────────────────────────────────┘
```

---

## Project Structure

```
.
├── create_ec2_servers.sh          # Provision EC2 master & worker instances
├── ansible_master_config.sh       # Install Ansible & AWS CLI on the master
├── change_name_of_workers.sh      # Tag running instances with sequential names
├── .gitignore                     # Ignores .pem and .pass files
├── README.md
│
└── playbooks/
    ├── ansible.cfg                # Ansible configuration (vault password file)
    ├── first_deploy.yaml          # Initial server setup (sysstat install)
    ├── production.yaml            # Main playbook: metric collection + email alert
    ├── group_vars/
    │   └── all.yaml               # Encrypted secrets (Ansible Vault)
    ├── inventory/
    │   └── aws_ec2.yaml           # Dynamic AWS EC2 inventory plugin config
    └── templates/
        └── server_report.html.j2  # HTML email template (table-based, inline styles)
```

---

## Scripts Reference

| Script | Arguments | Description |
|---|---|---|
| `create_ec2_servers.sh` | `--master` | Creates the Ansible master EC2 instance (t3.micro, Ubuntu) |
| `create_ec2_servers.sh` | `--worker` | Creates 4 worker EC2 instances (t3.micro, Ubuntu) |
| `ansible_master_config.sh` | *(none)* | Installs Ansible, AWS CLI v2, and system dependencies on the master |
| `change_name_of_workers.sh` | *(none)* | Tags running `env=dev` instances as `web-1`, `web-2`, etc. |

---

## Playbooks

### `first_deploy.yaml`
- Updates all system packages
- Installs `sysstat` (required for `mpstat` CPU monitoring via `/proc/stat`)

### `production.yaml`
The core monitoring playbook executed in two phases:

**Phase 1 — On each worker node:**
| Task | Command | Registered As |
|---|---|---|
| CPU Usage | `mpstat 1 1` → awk average | `cpu_usage` |
| RAM Usage | `free` → awk Mem% | `mem_usage` |
| Disk Usage | `df -h /` → awk usage% | `disk_usage` |

These are aggregated into a `server_status` dict (CPU, RAM, Disk).

**Phase 2 — On localhost (master):**
- Computes average metrics across all workers
- Renders the HTML email template with per-server breakdowns
- Sends via Gmail SMTP with configurable thresholds

---

## Email Report Design

The HTML template (`server_report.html.j2`) is built for maximum email client compatibility:

| Section | Description |
|---|---|
| **Header** | Dark gradient banner with report timestamp and server count |
| **Average Metrics** | Three colored cards (CPU/RAM/Disk) with icons, large values, and progress bars |
| **Per-Server Cards** | Each server as a full card with colored background, dot indicator, and individual metric bars |
| **Footer** | Dark gradient footer with threshold badges and generation info |

**Health status indicators:**
- ✅ **Green** — metric is within threshold
- ⚠️ **Red** — metric exceeds threshold
- Cards use tinted backgrounds (green/red) based on overall server health

> Uses table-based layout with all styles inlined — compatible with Gmail, Outlook, and all major clients.

---

## Security

| Measure | Implementation |
|---|---|
| **SSH keys** | `.pem` files excluded via `.gitignore` |
| **Vault password** | `.pass` files excluded via `.gitignore` |
| **Secrets** | Encrypted with Ansible Vault (`group_vars/all.yaml`) |
| **SMTP credentials** | Passed via vault variables at runtime |
| **SSH verification** | `StrictHostKeyChecking=accept-new` (safe auto-accept) |

---

## Configuration

### Thresholds
Edit in `playbooks/production.yaml`:

| Variable | Default | Description |
|---|---|---|
| `cpu_threshold` | 80% | CPU usage alert threshold |
| `ram_threshold` | 85% | RAM usage alert threshold |
| `disk_threshold` | 90% | Disk usage alert threshold |

### SMTP
Set these via Ansible Vault or `--extra-vars`:

| Variable | Description |
|---|---|
| `smtp_host` | SMTP server (e.g. `smtp.gmail.com`) |
| `smtp_port` | SMTP port (e.g. `587`) |
| `smtp_user` | Sender email address |
| `smtp_pass` | SMTP app password |
| `email_recipient` | Recipient email address |

### Vault Setup
```bash
# Create the vault password file (keep this secure!)
echo "your-vault-password" > playbooks/vault.pass

# Encrypt your secrets
ansible-vault encrypt playbooks/group_vars/all.yaml

# Edit encrypted vars
ansible-vault edit playbooks/group_vars/all.yaml
```

---

## Quick Start

> ⚠️ **Before running the scripts**, open `create_ec2_servers.sh` and replace the following with your own AWS resources:
> - **`--key-name`** — use your own EC2 key pair names (e.g. `ansible_master`, `ansible_worker_server`)
> - **`--security-group-ids`** — replace with your own security group IDs
> - **`--image-id`** — optionally change the AMI ID (currently Ubuntu 24.04 LTS in ap-south-2)
>
> The same key pair names are referenced in `playbooks/inventory/aws_ec2.yaml` (`ansible_ssh_private_key_file`) — make sure the `.pem` files exist locally.

```bash
# 1. Create EC2 instances
./create_ec2_servers.sh --master
./create_ec2_servers.sh --worker

# 2. SSH into the master and configure it
ssh -i ansible_master.pem ubuntu@<master-ip>
./ansible_master_config.sh

# 3. Tag workers
./change_name_of_workers.sh

# 4. First-time deploy (install sysstat)
ansible-playbook -i playbooks/inventory/aws_ec2.yaml playbooks/first_deploy.yaml

# 5. Run monitoring
ansible-playbook -i playbooks/inventory/aws_ec2.yaml playbooks/production.yaml
```

---

## Prerequisites

- **AWS account** with permissions to create EC2 instances, security groups, and key pairs
- **Gmail account** with an [App Password](https://support.google.com/accounts/answer/185833) configured
- **AWS CLI** configured with your credentials (`aws configure`)
- **Ansible** installed on the control node (or use the provisioning script)

---

## Built With

<div align="center">
  <img src="https://img.shields.io/badge/Ansible-EE0000?style=flat-square&logo=ansible&logoColor=white"/>
  <img src="https://img.shields.io/badge/AWS_EC2-FF9900?style=flat-square&logo=amazon-aws&logoColor=white"/>
  <img src="https://img.shields.io/badge/Ubuntu-E95420?style=flat-square&logo=ubuntu&logoColor=white"/>
  <img src="https://img.shields.io/badge/GNU_Bash-4EAA25?style=flat-square&logo=gnu-bash&logoColor=white"/>
  <img src="https://img.shields.io/badge/Gmail_SMTP-EA4335?style=flat-square&logo=gmail&logoColor=white"/>
</div>

---

<p align="center">
  Built with Ansible &bull; AWS &bull; &#x2764;&#xFE0F;
</p>
