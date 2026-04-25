#!/usr/sbin/dtrace -qs

/*
 * trace_file_opens.d
 *
 * Trace all file open operations system-wide.
 * Shows which process opened a file in real time.
 *
 * Usage: sudo dtrace -s trace_file_opens.d
 *        Press Ctrl+C to stop.
 */

syscall::openat:entry
{
    printf("%s (PID: %d) opened a file\n", execname, pid);
}
