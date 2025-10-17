terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.158"
    }
  }
}

data "yandex_vpc_network" "default" {
  name = "default"
}

resource "yandex_vpc_subnet" "nat" {
  name           = var.nat_subnet_name
  zone           = var.nat_subnet_zone
  network_id     = data.yandex_vpc_network.default.id
  v4_cidr_blocks = [var.nat_subnet_cidr]
}

resource "yandex_vpc_subnet" "private" {
  name           = var.private_subnet_name
  zone           = var.private_subnet_zone
  network_id     = data.yandex_vpc_network.default.id
  v4_cidr_blocks = [var.private_subnet_cidr]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

resource "yandex_vpc_security_group" "nat_sg" {
  name       = "${var.nat_subnet_name}-sg"
  network_id = data.yandex_vpc_network.default.id

  ingress {
    description    = "Allow HTTP from anywhere"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "SSH to port 2222 from admin ranges (for nginx proxy)"
    protocol       = "TCP"
    port           = 2222
    v4_cidr_blocks = var.admin_cidrs
  }

  ingress {
    description    = "SSH from admin ranges"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = var.admin_cidrs
  }

  ingress {
    description    = "Traffic from private subnet"
    protocol       = "ANY"
    v4_cidr_blocks = [var.private_subnet_cidr]
  }

  egress {
    description    = "Allow all egress"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "private_sg" {
  name       = "${var.private_subnet_name}-sg"
  network_id = data.yandex_vpc_network.default.id

  ingress {
    description    = "Allow HTTP from anywhere"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "SSH from NAT subnet"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = [var.nat_subnet_cidr]
  }

  ingress {
    description    = "ICMP from NAT subnet"
    protocol       = "ICMP"
    v4_cidr_blocks = [var.nat_subnet_cidr]
  }

  egress {
    description    = "Allow all egress traffic"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

data "yandex_compute_image" "nat_image" {
  family = var.nat_image_family
}

resource "yandex_compute_instance" "nat" {
  name = var.nat_instance_name
  zone = var.nat_subnet_zone

  resources {
    cores  = var.nat_cores
    memory = var.nat_memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.nat_image.id
      size     = var.nat_boot_disk_size
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.nat.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.nat_sg.id]
  }

  metadata = {
    user-data = <<-EOF
#cloud-config
package_update: true
packages:
  - iptables
  - netfilter-persistent
  - iptables-persistent
  - curl

users:
  - name: ${var.nat_admin_username}
    groups: sudo
    shell: /bin/bash
    sudo: ['ALL=(ALL) NOPASSWD:ALL']
    ssh_authorized_keys:
      - ${var.nat_admin_public_key}

write_files:
  - path: /etc/sysctl.d/99-ip-forward.conf
    permissions: "0644"
    content: |
      net.ipv4.ip_forward=1

  - path: /etc/iptables/setup-nat-forwarding.sh
    permissions: "0755"
    owner: root
    content: |
      #!/bin/bash
      LOGFILE="/var/log/nat-setup.log"
      echo "Starting NAT configuration at $(date)" > $LOGFILE

      NGINX_VM_IP="${var.nginx_vm_private_ip}"
      echo "NGINX VM IP: $NGINX_VM_IP" >> $LOGFILE

      echo "Enabling IP forwarding..." >> $LOGFILE
      sysctl -w net.ipv4.ip_forward=1
      echo "net.ipv4.ip_forward = $(cat /proc/sys/net/ipv4/ip_forward)" >> $LOGFILE

      echo "Clearing existing rules..." >> $LOGFILE
      iptables -t nat -F PREROUTING
      iptables -t nat -F POSTROUTING

      echo "Setting up MASQUERADE for outgoing traffic..." >> $LOGFILE
      iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

      echo "Setting up port forwarding for HTTP (80 -> $NGINX_VM_IP:80)..." >> $LOGFILE
      iptables -t nat -A PREROUTING -p tcp --dport 80 -j DNAT --to-destination $NGINX_VM_IP:80

      echo "Setting up port forwarding for SSH (2222 -> $NGINX_VM_IP:22)..." >> $LOGFILE
      iptables -t nat -A PREROUTING -p tcp --dport 2222 -j DNAT --to-destination $NGINX_VM_IP:22

      echo "Setting up FORWARD chain rules..." >> $LOGFILE
      iptables -A FORWARD -d $NGINX_VM_IP -j ACCEPT
      iptables -A FORWARD -s ${var.private_subnet_cidr} -j ACCEPT

      echo "Adding rules for established connections..." >> $LOGFILE
      iptables -A FORWARD -m state --state RELATED,ESTABLISHED -j ACCEPT

      echo "Testing connection to NGINX VM..." >> $LOGFILE
      timeout 5 curl -s http://$NGINX_VM_IP > /dev/null
      if [ $? -eq 0 ]; then
        echo "Connection to NGINX VM successful" >> $LOGFILE
      else
        echo "Connection to NGINX VM failed" >> $LOGFILE
      fi

      echo "Final NAT PREROUTING rules:" >> $LOGFILE
      iptables -t nat -L PREROUTING -n -v >> $LOGFILE
      echo "Final NAT POSTROUTING rules:" >> $LOGFILE
      iptables -t nat -L POSTROUTING -n -v >> $LOGFILE
      echo "Final FORWARD rules:" >> $LOGFILE
      iptables -L FORWARD -n -v >> $LOGFILE

      echo "Saving rules via netfilter-persistent..." >> $LOGFILE
      netfilter-persistent save
      echo "NAT setup completed at $(date)" >> $LOGFILE

  - path: /etc/systemd/system/setup-nat.service
    permissions: "0644"
    owner: root
    content: |
      [Unit]
      Description=Setup NAT forwarding rules
      After=network.target

      [Service]
      Type=oneshot
      ExecStart=/etc/iptables/setup-nat-forwarding.sh
      RemainAfterExit=yes

      [Install]
      WantedBy=multi-user.target

runcmd:
  - echo "Cloud-init starting at $(date)" > /var/log/cloud-init-output.log
  - sysctl -p /etc/sysctl.d/99-ip-forward.conf
  - chmod +x /etc/iptables/setup-nat-forwarding.sh
  - /etc/iptables/setup-nat-forwarding.sh
  - systemctl enable netfilter-persistent
  - systemctl enable setup-nat.service
  - systemctl start setup-nat.service
  - netfilter-persistent save
  - echo "Cloud-init completed at $(date)" >> /var/log/cloud-init-output.log
EOF
  }
}

resource "yandex_vpc_route_table" "private_rt" {
  name       = "${var.private_subnet_name}-rt"
  network_id = data.yandex_vpc_network.default.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    next_hop_address   = yandex_compute_instance.nat.network_interface[0].ip_address
  }
}