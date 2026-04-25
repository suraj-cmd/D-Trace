# D-Trace

A practical guide to **DTrace on Oracle Linux** — concepts, syntax, and ready-to-use example scripts for system observability and performance troubleshooting.

---

## What Is DTrace?

DTrace is a dynamic tracing framework available on Oracle Linux with the Unbreakable Enterprise Kernel (UEK). It lets you observe what a running system is doing in real time — kernel activity, system calls, application behavior — with minimal overhead and zero code changes.

Think of it as a **live X-ray for your operating system**.

### Key Characteristics

- **Safe for production** — low overhead, no system restarts required
- **Fully programmable** — write D programs (C-like syntax) to collect exactly what you need
- **Dynamic** — attach to live systems, observe, and detach
- **Aggregating** — summarize data in real time, in kernel space

### Platform Support

| Oracle Linux Version | Minimum Kernel |
|---|---|
| Oracle Linux 10 | UEK 8+ |
| Oracle Linux 9 | UEK R7+ |
| Oracle Linux 8 | UEK R6+ |

This implementation uses **eBPF** under the hood and is fully open source under the [Universal Permissive License (UPL) v1.0](https://opensource.org/licenses/UPL).

---

## Core Concepts

### Probes

Probes are observation points that fire when something specific happens in the system. Every probe has a four-part identifier:

```
provider:module:function:name
```

| Field | Description |
|---|---|
| `provider` | The DTrace provider (e.g., `syscall`, `dtrace`, `profile`) |
| `module` | Kernel module, library, or user-space program |
| `function` | The program function containing the probe |
| `name` | Semantic name (e.g., `entry`, `return`, `BEGIN`) |

**List all available probes:**

```bash
sudo dtrace -l
```

**Example output:**

```
   ID   PROVIDER     MODULE       FUNCTION       NAME
    1     dtrace                                  BEGIN
    2     dtrace                                  END
    4    syscall    vmlinux          read          entry
    5    syscall    vmlinux          read          return
    6    syscall    vmlinux         write          entry
```

### D Program Structure

```d
probe_description
/optional_predicate/
{
    statements;
}
```

- **Probe description** — which probes to enable
- **Predicate** — a filter condition (between `/ /`) that controls execution
- **Statements** — actions to perform when the probe fires

### Aggregations

DTrace processes data as it's traced, avoiding the need to store raw data:

| Function | Purpose |
|---|---|
| `count()` | Count events |
| `sum()` | Sum values |
| `min()` | Minimum value |
| `max()` | Maximum value |
| `avg()` | Average value |
| `quantize()` | Power-of-2 histogram |
| `lquantize()` | Linear histogram |

### Speculation

Trace data tentatively and decide later whether to keep or discard it — ideal for debugging intermittent issues where you're chasing a specific error condition.

---

## The D Language — Quick Reference

D is syntactically similar to C but purpose-built for tracing.

### Data Types

| Type | Size |
|---|---|
| `char` | 1 byte |
| `short` | 2 bytes |
| `int` | 4 bytes |
| `long` | 8 bytes |
| `long long` | 8 bytes |
| `string` | Variable |

Type aliases like `uint8_t`, `int64_t`, `uintptr_t` are also available.

### Operators

D supports the full set of ANSI C operators:

- **Arithmetic:** `+`, `-`, `*`, `/`, `%`
- **Relational:** `<`, `<=`, `>`, `>=`, `==`, `!=`
- **Logical:** `&&`, `||`, `^^`, `!`
- **Bitwise:** `&`, `|`, `^`, `~`, `<<`, `>>`
- **Assignment:** `=`, `+=`, `-=`, `*=`, `/=`, etc.
- **Ternary:** `condition ? expr1 : expr2`

### Key Differences from C

- **No control flow** — no `if/else`, `for`, `while`. Use predicates and the ternary operator instead.
- **Built-in aggregations** — first-class statistical constructs.
- **Kernel type access** — use the backtick operator (e.g., `vmlinux`task_struct`).
- **Safety** — automatic division-by-zero detection; no kernel state modification.

---

## Example Scripts

All examples are in the [`examples/`](./examples/) directory.

### 1. Count System Calls by Command

```d
#!/usr/sbin/dtrace -qs

syscall:::entry
/execname == "date"/
{
    @calls[probefunc] = count();
}
```

### 2. Monitor Read/Write I/O by Process

```d
#!/usr/sbin/dtrace -qs

syscall::read:entry,
syscall::write:entry
{
    @io[execname, probefunc] = count();
}
```

### 3. Trace File Opens System-Wide

```d
#!/usr/sbin/dtrace -qs

syscall::openat:entry
{
    printf("%s opened a file\n", execname);
}
```

### 4. Measure System Call Latency

```d
#!/usr/sbin/dtrace -qs

syscall:::entry
{
    self->ts = timestamp;
}

syscall:::return
/self->ts/
{
    @time[execname, probefunc] = quantize(timestamp - self->ts);
    self->ts = 0;
}
```

### 5. Track Process Creation

```d
#!/usr/sbin/dtrace -qs

proc:::exec-success
{
    printf("New process: %s (PID: %d, Parent: %d)\n",
        execname, pid, ppid);
}
```

---

## Getting Started

### Install DTrace

On Oracle Linux with UEK:

```bash
sudo dnf install dtrace-utils
```

### Verify Installation

```bash
sudo dtrace -l | head -20
```

### Run Your First Script

```bash
# One-liner: count system calls for 5 seconds
sudo dtrace -n 'syscall:::entry { @[execname] = count(); }' -c 'sleep 5'
```

### Run a Script File

```bash
sudo dtrace -s examples/count_syscalls.d
```

---

## Project Structure

```
D-Trace/
├── README.md              # This file
├── LICENSE                 # UPL v1.0
├── .gitignore
├── examples/
│   ├── count_syscalls.d       # Count syscalls by command
│   ├── io_by_process.d        # Monitor read/write I/O
│   ├── trace_file_opens.d     # Trace file opens
│   ├── syscall_latency.d      # Measure syscall latency
│   └── track_processes.d      # Track process creation
└── docs/
    └── d-language-reference.md  # D language quick reference
```

---

## Resources

- [Oracle DTrace Documentation](https://docs.oracle.com/en/operating-systems/oracle-linux/dtrace-v2-guide/)
- [DTrace Source Code (GitHub)](https://github.com/oracle/dtrace-utils)
- [eBPF Documentation](https://ebpf.io/)
- [Oracle Linux Documentation](https://docs.oracle.com/en/operating-systems/oracle-linux/)

---

## Author

**Suraj** — Senior Support Engineer specializing in enterprise Linux, cloud platforms, and infrastructure engineering.

- [LinkedIn Article: DTrace on Linux — A Practical Guide](https://linkedin.com)

---

## License

This project is licensed under the [Universal Permissive License (UPL), Version 1.0](./LICENSE).
