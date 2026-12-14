# Prometheus, Grafana, and Alertmanager on AWS

A Terraform project that deploys an application server and a monitoring server on AWS. The application server runs `node_exporter`, while the monitoring server runs Prometheus, Grafana, and Alertmanager in Docker containers.

## Architecture

- Two EC2 instances in a public subnet
- Application server:
  - Runs a Docker containerized Node Exporter on port `9100`
- Monitoring server:
  - Prometheus on port `9090`
  - Grafana on port `3000`
  - Alertmanager on port `9093`
- AWS Security Groups restrict Node Exporter access to the monitoring server and SSH/dashboard access to your configured IP address
- Terraform generates the monitoring server configuration at creation time

```text
Browser
   |
   | :3000
   v
+-------------------+       private network       +-------------------+
| Monitoring EC2    | --------------------------> | Application EC2   |
| Prometheus        |       :9100 scrape          | Node Exporter     |
| Grafana           |                             +-------------------+
| Alertmanager      |
+-------------------+
```

## Prerequisites

- AWS account and configured AWS credentials
- Terraform `1.5` or newer
- An Ubuntu 24.04 AMI ID for your AWS region
- An SSH public key
- A public IP address in CIDR format, such as `203.0.113.10/32`
- A Gmail application password if you want email alerts

For Gmail alerts, create an application password through Google Account security settings. Do not use or commit your normal account password.

## Repository Structure

```text
.
├── app/
│   └── app_user_data.sh
├── monitoring/
│   ├── alertmanager/
│   │   └── alertmanager.yml
│   ├── grafana/
│   │   └── provisioning/datasources/prometheus.yml
│   ├── prometheus/
│   │   ├── alerts.yml
│   │   └── prometheus.yml
│   ├── docker-compose.yml
│   └── monitoring_user_data.sh
└── terraform/
    ├── ec2.tf
    ├── security_group.tf
    └── terraform.tfvars
```

## Configuration

Update `terraform/terraform.tfvars` with values for your environment:

```hcl
aws_region         = "ap-south-1"
project_name       = "prometheus-monitoring"
vpc_cidr           = "10.0.0.0/16"
public_subnet_cidr = "10.0.1.0/24"
availability_zone  = "ap-south-1a"

# Replace with an Ubuntu 24.04 AMI ID for ap-south-1
ami_id = "ami-xxxxxxxxxxxxxxxxx"

app_instance_type        = "t3.micro"
monitoring_instance_type = "t3.small"

# Your public IP address with /32
my_ip_cidr = "203.0.113.10/32"

# Absolute path to an SSH public key
public_key_path = "/home/your-user/.ssh/id_ed25519.pub"
```

Before deploying, configure email alerting in `monitoring/alertmanager/alertmanager.yml`.

> [!IMPORTANT]
> Never commit an SMTP password or another credential to this repository. Remove any existing secret from Git history and revoke it before sharing the repository.

## Deployment

Initialize Terraform:

```bash
cd terraform
terraform init
```

Review the deployment plan:

```bash
terraform plan
```

Create the AWS resources:

```bash
terraform apply
```

Terraform prints the public IP addresses and Grafana URL after deployment.

## Access

Open Grafana using the URL from the Terraform output:

```text
http://<monitoring-public-ip>:3000
```

The default Grafana credentials are:

```text
Username: admin
Password: admin
```

Grafana will prompt you to change the initial password after the first login.

Prometheus runs on port `9090` and is not published to the host by the included Docker Compose file. To access it publicly, publish port `9090` in `docker-compose.yml` and use:

```text
http://<monitoring-public-ip>:9090
```

Alertmanager runs on port `9093` and is not published to the host by the included Docker Compose file. To access it publicly, publish port `9093` in `docker-compose.yml` and use:

```text
http://<monitoring-public-ip>:9093
```

SSH into an instance:

```bash
ssh -i /path/to/private-key ubuntu@<instance-public-ip>
```

## Checking the Services

SSH into the application server and verify Node Exporter:

```bash
docker ps
curl http://localhost:9100/metrics
```

SSH into the monitoring server and verify Docker containers:

```bash
docker ps
docker compose -f /opt/monitoring/docker-compose.yml ps
```

Useful Prometheus checks:

- Open Status > Targets to confirm `node-exporter` is `UP`
- Open Status > Rules to verify alert rules loaded successfully
- Open Graph and query `up`

## Included Alerts

The configuration includes these example alerts:

- `NodeExporterDown`: Fires after Node Exporter has been unavailable for one minute
- `HighCPUUsage`: Fires when CPU usage exceeds 85 percent for five minutes

You can add or modify alert rules in `monitoring/prometheus/alerts.yml`.

## Troubleshooting

### Grafana is unavailable

Check that:

- TCP port `3000` is allowed in the monitoring security group
- `my_ip_cidr` contains your current public IP address
- Docker containers are running on the monitoring server

```bash
docker logs grafana
docker logs prometheus
docker logs alertmanager
```

### Prometheus cannot scrape Node Exporter

Check that:

- Port `9100` is allowed from the monitoring security group
- The application private IP is present in `prometheus.yml`
- Node Exporter is running:

```bash
docker logs node-exporter
```

Test connectivity from the monitoring server:

```bash
curl http://<application-private-ip>:9100/metrics
```

### Alert emails are not received

Check the Alertmanager logs:

```bash
docker logs alertmanager
```

Common causes include an invalid SMTP application password, the wrong Gmail account, missing TLS settings, or receiver-name mismatches in `alertmanager.yml`.

## Cleanup

Remove all resources created by Terraform:

```bash
cd terraform
terraform destroy
```
# owner
M.dilakshithan