# fish-k8s

Fish shell plugin for fast Kubernetes namespace and context switching.

It provides:

- `kns`: switch the namespace on the current kubectl context.
- `ktx`: switch the current kubectl context.

Both commands support interactive selection with `fzf` and direct switching by
argument.

## Dependencies

- fish
- kubectl
- fzf

Direct switching only requires `kubectl`. Interactive selection and query
fallback require `fzf`.

## Installation

With Fisher:

```fish
fisher install victortrac/fish-k8s
```

For local development:

```fish
set -U fish_function_path /path/to/fish-k8s/functions $fish_function_path
set -U fish_complete_path /path/to/fish-k8s/completions $fish_complete_path
```

## Usage

Switch namespaces interactively:

```fish
kns
```

Switch directly:

```fish
kns payments
```

Seed the interactive namespace picker with a query:

```fish
kns pay
```

Switch contexts interactively:

```fish
ktx
```

Switch directly:

```fish
ktx prod
```

Seed the interactive context picker with a query:

```fish
ktx pr
```

## Tests

Run the fish test suite:

```fish
fish tests/run.fish
```

The tests use fake `kubectl` and `fzf` commands, so they do not require access to
a Kubernetes cluster.
