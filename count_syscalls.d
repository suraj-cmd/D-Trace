#!/usr/sbin/dtrace -qs

/*
 * count_syscalls.d
 *
 * Count system calls made by a specific command.
 * Modify the execname predicate to target different processes.
 *
 * Usage: sudo dtrace -s count_syscalls.d
 *        Then run the target command (e.g., 'date') in another terminal.
 *        Press Ctrl+C to see results.
 */

syscall:::entry
/execname == "date"/
{
    @calls[probefunc] = count();
}
