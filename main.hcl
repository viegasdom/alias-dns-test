resource "lab" "alias_dns_test" {
  title       = "Alias DNS test"
  description = "Verifies container and VM DNS naming: multi-network per-network resolution, scoped and alias names, short-name suppression, and reverse lookups."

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
