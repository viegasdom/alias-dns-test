resource "terminal" "client" {
  target = resource.container.client
  shell  = "/bin/bash"
}

resource "terminal" "vm" {
  target = resource.vm.box
  shell  = "/bin/bash"
}
