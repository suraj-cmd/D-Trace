#!/usr/sbin/dtrace -qs

/*
 * track_processes.d
 *
 * Track new process creation across the system.
 * Shows process name, PID, and parent PID for each new process.
 *
 * Usage: sudo dtrace -s track_processes.d
 *        Press Ctrl+C to stop.
 */

proc:::exec-success
{
    printf("New process: %s (PID: %d, Parent PID: %d)\n",
        execname, pid, ppid);
}
