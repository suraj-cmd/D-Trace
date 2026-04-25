#!/usr/sbin/dtrace -qs

/*
 * io_by_process.d
 *
 * Monitor read and write system calls grouped by process name.
 * Useful for identifying which processes are doing the most I/O.
 *
 * Usage: sudo dtrace -s io_by_process.d
 *        Press Ctrl+C to see results.
 */

syscall::read:entry,
syscall::write:entry
{
    @io[execname, probefunc] = count();
}
