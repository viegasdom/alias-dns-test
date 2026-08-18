resource "lab" "alias_dns_test" {
  title       = "Alias DNS test"
  description = "Verifies container and VM network alias DNS resolution (UNA-587 and UNA-588)."

  settings {
    timelimit {
      duration = "1h"
    }
    idle {
      enabled = false
    }
  }

  layout = resource.layout.main

  content {
    chapter "checks" {
      title = "Checks"

      page "checks" {
        title     = "DNS alias checks"
        reference = resource.page.checks
      }
    }
  }
}
