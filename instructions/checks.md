# DNS naming checks

The sandbox has two networks, `alpha` (10.60.0.0/24) and `beta` (10.61.0.0/24),
and three resources:

| Resource | Type | alpha | beta | alias |
|----------|------|-------|------|-------|
| `svc` | container | 10.60.0.10 | 10.61.0.10 | `frontend` |
| `svc` | vm | 10.60.0.20 | 10.61.0.20 | `myvm` |
| `client` | container | 10.60.0.30 | - | - |

The container and the VM deliberately share the name `svc` to exercise short-name
suppression across types.

Run the forward and reverse checks from the **client** terminal. Run the VM
checks from the **vm** terminal.

## Naming scheme

Every resource is registered as:

- `<name>.<type>.<network>.sandbox.internal` (per-network, unambiguous)
- `<name>.<network>.sandbox.internal` (short, dropped when two resources share it)
- `<alias>.<network>.sandbox.internal` (per-network alias)
- `<name>.<type>.sandbox.internal` and bare `<alias>` (flat, backward compatible)

Containers get the networks as search domains, so a short name like
`svc.container.alpha` completes on its own. The VM guest needs the full
`.sandbox.internal` for single-label names.

## client terminal: forward

```bash
# Multi-network container resolves to the per-network IP.
getent hosts svc.container.alpha.sandbox.internal   # -> 10.60.0.10
getent hosts svc.container.beta.sandbox.internal    # -> 10.61.0.10

# Multi-network VM resolves to the per-network IP.
getent hosts svc.vm.alpha.sandbox.internal          # -> 10.60.0.20
getent hosts svc.vm.beta.sandbox.internal           # -> 10.61.0.20

# Search domain completes a short name (client is on alpha).
getent hosts svc.container.alpha                    # -> 10.60.0.10

# Aliases, per-network and bare.
getent hosts frontend.alpha.sandbox.internal        # -> 10.60.0.10
getent hosts frontend.beta.sandbox.internal         # -> 10.61.0.10
getent hosts frontend                               # -> 10.60.0.10 and 10.61.0.10
getent hosts myvm.alpha.sandbox.internal            # -> 10.60.0.20
getent hosts myvm                                   # resolves

# Flat type FQDN (registered once, to the first network).
getent hosts svc.container.sandbox.internal         # -> 10.60.0.10
```

## client terminal: suppression

`svc` is produced by both the container and the VM, so the bare short name is
ambiguous and is not registered. The type-qualified names above still resolve.

```bash
getent hosts svc.alpha.sandbox.internal             # NO answer (exit 2)
getent hosts svc.beta.sandbox.internal              # NO answer (exit 2)
```

`client` is unique, so its short name does resolve:

```bash
getent hosts client.alpha.sandbox.internal          # -> 10.60.0.30
```

## client terminal: reverse

Each IP resolves back to its canonical name, the longest registered FQDN.

```bash
getent hosts 10.60.0.10   # -> svc.container.alpha.sandbox.internal
getent hosts 10.61.0.10   # -> svc.container.beta.sandbox.internal
getent hosts 10.60.0.20   # -> svc.vm.alpha.sandbox.internal
getent hosts 10.61.0.20   # -> svc.vm.beta.sandbox.internal
```

## vm terminal

The guest resolver is the lab DNS, injected via cloud-init. Use full names.

```bash
getent hosts svc.container.alpha.sandbox.internal   # -> 10.60.0.10
getent hosts svc.container.beta.sandbox.internal    # -> 10.61.0.10
getent hosts client.alpha.sandbox.internal          # -> 10.60.0.30

# Ambiguous short name is suppressed here too.
getent hosts svc.alpha.sandbox.internal             # NO answer
```

## Notes

- The bare resource name (`getent hosts svc`) is not registered; use an alias or
  a type-qualified name.
- The zone is `sandbox.internal`. `*.instruqt.internal` does not resolve.
