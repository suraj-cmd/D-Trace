# D Language Quick Reference

A concise reference for the D programming language used in DTrace scripts.

---

## Program Structure

```d
probe_description
/predicate/
{
    statements;
}
```

A D program consists of one or more **clauses**. Each clause has:
- A **probe description** — specifies which probes to enable
- An optional **predicate** — a boolean filter between `/ /`
- **Statements** — actions enclosed in `{ }`, separated by `;`

---

## Probe Description Format

```
provider:module:function:name
```

### Shorthand Rules

| Format | Matches |
|---|---|
| `name` | Probe name only |
| `function:name` | Function + name |
| `module:function:name` | Module + function + name |
| `provider:module:function:name` | Full match |

### Pattern Matching

| Symbol | Meaning |
|---|---|
| `*` | Match any string |
| `?` | Match any single character |
| `[...]` | Match any character in set |
| `\` | Escape next character |

**Example:** `sdt:::tcp*` matches all SDT probes starting with "tcp".

---

## Data Types

### Integer Types

| Type | Size |
|---|---|
| `char` | 1 byte |
| `short` | 2 bytes |
| `int` | 4 bytes |
| `long` | 8 bytes |
| `long long` | 8 bytes |

### Type Aliases

`int8_t`, `int16_t`, `int32_t`, `int64_t`, `uint8_t`, `uint16_t`, `uint32_t`, `uint64_t`, `intptr_t`, `uintptr_t`

### Other Types

| Type | Description |
|---|---|
| `string` | ASCII string |
| `float` | 4-byte floating point (no arithmetic) |
| `double` | 8-byte floating point (no arithmetic) |

---

## Constants

### Integer Constants

```d
12345       /* decimal */
012345      /* octal (leading zero) */
0x12345     /* hexadecimal */
```

**Suffixes:** `u/U` (unsigned), `l/L` (long), `ul/UL`, `ll/LL`, `ull/ULL`

### String Constants

```d
"hello world"       /* string */
'a'                 /* character (int type) */
```

### Escape Sequences

`\a` `\b` `\f` `\n` `\r` `\t` `\v` `\\` `\?` `\'` `\"` `\0oo` `\xhh` `\0`

---

## Operators

### Arithmetic
`+` `-` `*` `/` `%`

### Relational
`<` `<=` `>` `>=` `==` `!=`

### Logical
`&&` (AND) `||` (OR) `^^` (XOR) `!` (NOT)

### Bitwise
`&` `|` `^` `~` `<<` `>>`

### Assignment
`=` `+=` `-=` `*=` `/=` `%=` `|=` `&=` `^=` `<<=` `>>=`

### Other
`++` `--` (increment/decrement)
`?:` (ternary conditional)
`sizeof` `offsetof` `stringof`

---

## Aggregations

```d
@name[keys] = function(value);
```

| Function | Description |
|---|---|
| `count()` | Count occurrences |
| `sum(expr)` | Sum of values |
| `avg(expr)` | Average |
| `min(expr)` | Minimum |
| `max(expr)` | Maximum |
| `quantize(expr)` | Power-of-2 histogram |
| `lquantize(expr, lo, hi, step)` | Linear histogram |

---

## Built-in Variables

| Variable | Description |
|---|---|
| `pid` | Process ID |
| `ppid` | Parent process ID |
| `uid` | User ID |
| `execname` | Process name |
| `timestamp` | Nanosecond timestamp |
| `probeprov` | Probe provider name |
| `probemod` | Probe module name |
| `probefunc` | Probe function name |
| `probename` | Probe name |
| `arg0`–`arg9` | Probe arguments |
| `self->var` | Thread-local variable |
| `this->var` | Clause-local variable |

---

## Common Patterns

### Count events by name
```d
syscall:::entry { @[probefunc] = count(); }
```

### Filter by process
```d
syscall:::entry /execname == "nginx"/ { /* ... */ }
```

### Measure latency
```d
syscall:::entry { self->ts = timestamp; }
syscall:::return /self->ts/ {
    @lat[probefunc] = quantize(timestamp - self->ts);
    self->ts = 0;
}
```

### Conditional expression (no if/else in D)
```d
x = (i == 0) ? "zero" : "non-zero";
```

---

## Type Namespaces

Access kernel types using the backtick operator:

```d
sizeof(struct vmlinux`task_struct)
```

| Namespace | Contents |
|---|---|
| `C` | ANSI C intrinsics + preprocessor types |
| `D` | D intrinsics + program-defined types |
| `module_name` | Types from that kernel module |

---

## Script Header

Make a D script executable:

```d
#!/usr/sbin/dtrace -qs
```

Set options via pragma:

```d
#pragma D option quiet
#pragma D option bufsize=4m
```
