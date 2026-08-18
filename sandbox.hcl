resource "network" "svc" {
  subnet = "10.60.0.0/24"
}

# Target container reachable by its alias "mytarget".
resource "container" "cache" {
  image { name = "ubuntu:24.04" }
  command = ["tail", "-f", "/dev/null"]

  network {
    id      = resource.network.svc.meta.id
    aliases = ["mytarget"]
  }
}

# Container that must resolve the target's alias (short + FQDN).
resource "container" "client" {
  image { name = "ubuntu:24.04" }
  command = ["tail", "-f", "/dev/null"]

  network {
    id = resource.network.svc.meta.id
  }

  health_check {
    timeout = "120s"
    exec {
      script = <<-EOT
        set -e
        getent hosts mytarget
        getent hosts mytarget.sandbox.internal
      EOT
    }
  }
}

# VM reachable by its alias "myvm"; must also resolve the container alias.
resource "vm" "box" {
  image { name = "ubuntu:24.04" }

  network {
    id      = resource.network.svc.meta.id
    aliases = ["myvm"]
  }

  health_check {
    timeout = "120s"
    exec {
      script = <<-EOT
        set -e
        getent hosts mytarget.sandbox.internal
        getent hosts myvm.sandbox.internal
      EOT
    }
  }
}
