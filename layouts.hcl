resource "layout" "main" {
  column {
    tab "client" {
      target = resource.terminal.client
    }
    tab "vm" {
      target = resource.terminal.vm
    }
  }

  column {
    instructions {}
  }
}
