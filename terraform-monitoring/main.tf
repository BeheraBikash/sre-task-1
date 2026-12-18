variable "project_id" {
  type    = string
  default = "sre-task-beherabikash"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

resource "google_compute_network" "monitoring" {
  name                    = "monitoring-net"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "monitoring" {
  name          = "monitoring-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  network       = google_compute_network.monitoring.id
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "allow-ssh"
  network = google_compute_network.monitoring.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_firewall" "allow_http_nginx" {
  name    = "allow-http-nginx"
  network = google_compute_network.monitoring.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["prometheus"]
}

resource "google_compute_firewall" "allow_9100_from_prometheus" {
  name    = "allow-9100-from-prometheus"
  network = google_compute_network.monitoring.name

  allow {
    protocol = "tcp"
    ports    = ["9100"]
  }

  source_ranges = ["${google_compute_instance.prometheus.network_interface[0].network_ip}/32"]
  target_tags   = ["node-exporter"]
}

resource "google_compute_instance" "prometheus" {
  name         = "prometheus-server"
  machine_type = "e2-small"
  zone         = var.zone
  tags         = ["prometheus"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.monitoring.id

    access_config {
    }
  }
}

resource "google_compute_instance" "node_exporter" {
  name         = "node-exporter"
  machine_type = "e2-micro"
  zone         = var.zone
  tags         = ["node-exporter"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.monitoring.id

    access_config {
    }
  }
}

output "prometheus_public_ip" {
  value = google_compute_instance.prometheus.network_interface[0].access_config[0].nat_ip
}

output "exporter_internal_ip" {
  value = google_compute_instance.node_exporter.network_interface[0].network_ip
}

output "exporter_public_ip" {
  value = google_compute_instance.node_exporter.network_interface[0].access_config[0].nat_ip
}
