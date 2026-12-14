resource "aws_key_pair" "main" {
  key_name   = "${var.project_name}-key"
  public_key = file(var.public_key_path)

  tags = {
    Name = "${var.project_name}-key"
  }
}

resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.app_instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = aws_key_pair.main.key_name

  associate_public_ip_address = true
  user_data = file("${path.module}/../app/app_user_data.sh")

  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-app-server"
  }
}

resource "aws_instance" "monitoring" {
  ami                    = var.ami_id
  instance_type          = var.monitoring_instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.monitoring.id]
  key_name               = aws_key_pair.main.key_name

  associate_public_ip_address = true
  user_data = templatefile(
    "${path.module}/../monitoring/monitoring_user_data.sh",
    {
        app_private_ip       = aws_instance.app.private_ip
        docker_compose_b64   = filebase64("${path.module}/../monitoring/docker-compose.yml")
        prometheus_config_b64 = filebase64("${path.module}/../monitoring/prometheus/prometheus.yml")
        alert_rules_b64      = filebase64("${path.module}/../monitoring/prometheus/alerts.yml")
        alertmanager_config_b64 = filebase64("${path.module}/../monitoring/alertmanager/alertmanager.yml")
        grafana_datasource_b64 = filebase64("${path.module}/../monitoring/grafana/provisioning/datasources/prometheus.yml")
    }
  )

  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-monitoring-server"
  }
}