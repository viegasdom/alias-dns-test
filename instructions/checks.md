# DNS alias checks

The sandbox has two containers and a VM on one network:

- `cache` container, alias `mytarget`
- `client` container (open the **client** terminal)
- `box` VM, alias `myvm` (open the **vm** terminal)

If the lab provisioned, the automated health checks already passed: `client`
resolved `mytarget` and `mytarget.sandbox.internal`, and the VM resolved
`mytarget` and `myvm.sandbox.internal`.

## Manual checks

From the **client** terminal:

```bash
getent hosts mytarget                     # container alias, short
getent hosts mytarget.sandbox.internal    # container alias, FQDN
getent hosts myvm                         # VM alias
```

From the **vm** terminal:

```bash
getent hosts mytarget
getent hosts myvm.sandbox.internal
```

## Expected

- All of the above resolve.
- `getent hosts cache` (the bare resource name) does **not** resolve; use the
  alias or the FQDN `cache.container.sandbox.internal`.
- `getent hosts mytarget.container.instruqt.internal` does **not** resolve; the
  zone is `sandbox.internal`, not `instruqt.internal`.
