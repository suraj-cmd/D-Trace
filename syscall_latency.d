#!/usr/sbin/dtrace -qs

/*
 * syscall_latency.d
 *
 * Measure the time spent in each system call per process.
 * Outputs a power-of-2 histogram (quantize) of latencies in nanoseconds.
 *
 * Usage: sudo dtrace -s syscall_latency.d
 *        Press Ctrl+C to see results.
 */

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
