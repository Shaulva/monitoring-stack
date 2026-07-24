terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.5.0"
}

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

resource "oci_core_vcn" "monitoring_vcn" {
  compartment_id = var.compartment_ocid
  cidr_block     = "10.0.0.0/16"
  display_name   = "monitoring-vcn"
  dns_label      = "monitoringvcn"
}

resource "oci_core_internet_gateway" "monitoring_igw" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.monitoring_vcn.id
  display_name   = "monitoring-igw"
  enabled        = true
}

resource "oci_core_route_table" "monitoring_rt" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.monitoring_vcn.id
  display_name   = "monitoring-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.monitoring_igw.id
  }
}

resource "oci_core_security_list" "monitoring_sl" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.monitoring_vcn.id
  display_name   = "monitoring-sl"

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  ingress_security_rules {
    source   = "0.0.0.0/0"
    protocol = "6" # 6 = TCP
    tcp_options {
      min = 22
      max = 22
    }
  }

  ingress_security_rules {
    source   = "0.0.0.0/0"
    protocol = "6"
    tcp_options {
      min = 80
      max = 80
    }
  }

  ingress_security_rules {
    source   = "0.0.0.0/0"
    protocol = "6"
    tcp_options {
      min = 443
      max = 443
    }
  }
}

resource "oci_core_subnet" "monitoring_subnet" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.monitoring_vcn.id
  cidr_block                 = "10.0.1.0/24"
  display_name               = "monitoring-subnet"
  dns_label                  = "monitoringsub"
  route_table_id             = oci_core_route_table.monitoring_rt.id
  security_list_ids          = [oci_core_security_list.monitoring_sl.id]
  prohibit_public_ip_on_vnic = false # on veut une IP publique
}

data "oci_core_images" "ubuntu_arm" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order                = "DESC"
}

resource "oci_core_instance" "monitoring_vm" {
  compartment_id      = var.compartment_ocid
  availability_domain = var.availability_domain
  display_name        = "monitoring-vm"
  shape                = "VM.Standard.A1.Flex" # shape ARM du Free Tier

  shape_config {
    ocpus         = var.instance_ocpus
    memory_in_gbs = var.instance_memory_in_gbs
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.monitoring_subnet.id
    assign_public_ip = true
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_arm.images[0].id
  }

  metadata = {
    ssh_authorized_keys = file(var.ssh_public_key_path)
  }
}
