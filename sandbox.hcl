resource "network" "alpha" {
  subnet = "10.60.0.0/24"
}

resource "network" "beta" {
  subnet = "10.61.0.0/24"
}

# Multi-network container. Shares the short name "svc" with the VM below, so the
# bare short name svc.<network>.sandbox.internal is ambiguous and suppressed;
# the type-qualified svc.container.<network>.sandbox.internal stays.
resource "container" "svc" {
  image { name = "ubuntu:24.04" }
  command = ["tail", "-f", "/dev/null"]

  network {
    id         = resource.network.alpha.meta.id
    ip_address = "10.60.0.10"
    aliases    = ["frontend"]
  }

  network {
    id         = resource.network.beta.meta.id
    ip_address = "10.61.0.10"
    aliases    = ["frontend"]
  }
}

# Multi-network VM sharing the short name "svc" with the container.
resource "vm" "svc" {
  image { name = "ubuntu:24.04" }

  network {
    id         = resource.network.alpha.meta.id
    ip_address = "10.60.0.20"
    aliases    = ["myvm"]
  }

  network {
    id         = resource.network.beta.meta.id
    ip_address = "10.61.0.20"
    aliases    = ["myvm"]
  }

  # Light readiness gate: the guest is up and its resolver answers a lab name.
  health_check {
    timeout = "300s"
    exec {
      script = "getent hosts svc.container.alpha.sandbox.internal"
    }
  }
}

# Single-network client terminal to run the manual checks from a container.
resource "container" "client" {
  image { name = "ubuntu:24.04" }
  command = ["tail", "-f", "/dev/null"]

  network {
    id         = resource.network.alpha.meta.id
    ip_address = "10.60.0.30"
  }

  # Light readiness gate.
  health_check {
    timeout = "120s"
    exec {
      script = "getent hosts svc.container.alpha.sandbox.internal"
    }
  }
}
