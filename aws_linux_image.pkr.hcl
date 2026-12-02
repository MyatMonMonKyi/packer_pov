locals {
  services = {
    customer_profile = {
      prefix        = "customer_profile"
      listen_addr   = "0.0.0.0:9090"
      message       =  "HelloCloudBank | Retail Banking | Customer Profile Instance"
      //upstream_urls =  "http://<alb IP or instance ip of statement ec2>:9091"
      upstream_urls = "http://xxxx:9091"
    }
    account = {
      prefix        = "account"
      listen_addr   = "0.0.0.0:9091"
      message       =  "HelloCloudBank | Retail Banking | Account Instance"
      //upstream_urls =  "http://<alb IP or instance ip of statement ec2>:9092"
      upstream_urls =  "http://13.213.32.37:9092"
    }
    statement = {
      prefix        = "statement"
      listen_addr   = "0.0.0.0:9092"
      message       =  "HelloCloudBank | Retail Banking | Statement Instance"
      upstream_urls =  ""
    }
  }
}
source "amazon-ebs" "customer_profile" {
  ami_name = "${var.owner}-ubuntu-ami-${local.services["customer_profile"].prefix}-{{timestamp}}"
  region = "${var.aws_region}"
  instance_type = var.aws_instance_type
#   ami_groups = ["all"] # makes AMI public
  tags = {
    Name = "${var.owner}-ubuntu-ami-${local.services["customer_profile"].prefix}"
  }
  source_ami_filter {
      filters = {
        virtualization-type = "hvm"
        name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
        // name = "ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"
        // name = "ubuntu/images/*ubuntu-bionic-18.04-amd64-server-*"
        root-device-type = "ebs"
      }
      owners = ["099720109477"]
      most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ubuntu"
}
source "amazon-ebs" "account" {
  ami_name = "${var.owner}-ubuntu-ami-${local.services["account"].prefix}-{{timestamp}}"
  region = "${var.aws_region}"
  instance_type = var.aws_instance_type
#   ami_groups = ["all"] # makes AMI public
  tags = {
    Name = "${var.owner}-ubuntu-ami-${local.services["account"].prefix}"
  }
  source_ami_filter {
      filters = {
        virtualization-type = "hvm"
        name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
        // name = "ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"
        // name = "ubuntu/images/*ubuntu-bionic-18.04-amd64-server-*"
        root-device-type = "ebs"
      }
      owners = ["099720109477"]
      most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ubuntu"
}
source "amazon-ebs" "statement" {
  ami_name = "${var.owner}-ubuntu-ami-${local.services["statement"].prefix}-{{timestamp}}"
  region = "${var.aws_region}"
  instance_type = var.aws_instance_type
#   ami_groups = ["all"] # makes AMI public
  tags = {
    Name = "${var.owner}-ubuntu-ami-${local.services["statement"].prefix}"
  }
  source_ami_filter {
      filters = {
        virtualization-type = "hvm"
        name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
        // name = "ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"
        // name = "ubuntu/images/*ubuntu-bionic-18.04-amd64-server-*"
        root-device-type = "ebs"
      }
      owners = ["099720109477"]
      most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = [
    "source.amazon-ebs.customer_profile",
    "source.amazon-ebs.account",
    "source.amazon-ebs.statement"
  ]

  provisioner "shell" {
    inline = [
      "sleep 10",
      "set -e",
      "sudo apt-get update -y && sudo apt-get install -y unzip curl",
      "curl -fSL -o /tmp/fake_service_linux_amd64.zip https://github.com/nicholasjackson/fake-service/releases/download/v0.26.2/fake_service_linux_amd64.zip",
      "unzip -o /tmp/fake_service_linux_amd64.zip -d /tmp/fake-service",
      "sudo mv /tmp/fake-service/fake-service /home/ubuntu/fake-service",
      "sudo chmod 0755 /home/ubuntu/fake-service",
      "rm -rf /tmp/fake_service_linux_amd64.zip /tmp/fake-service",
      "cat <<'EOF' | sudo tee /etc/systemd/system/fake-service.service >/dev/null",
      "[Unit]",
      "Description=${local.services[source.name].prefix}",
      "After=network-online.target",
      "Wants=network-online.target",
      "",
      "[Service]",
      "Type=simple",
      "",
      "Environment=\"LISTEN_ADDR=${local.services[source.name].listen_addr}\"",
      "Environment=\"NAME=${local.services[source.name].prefix}\"",
      "Environment=\"MESSAGE=${local.services[source.name].message}\"",
      "Environment=\"UPSTREAM_URIS=${local.services[source.name].upstream_urls}\"",
      "ExecStart=/home/ubuntu/fake-service",
      "",
      "User=ubuntu",
      "Group=ubuntu",
      "",
      "Restart=always",
      "RestartSec=5",
      "",
      "[Install]",
      "WantedBy=multi-user.target",
      "EOF",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable fake-service.service",
      "sudo systemctl start fake-service.service"
    ]
  }
}
