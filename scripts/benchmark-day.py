#!/usr/bin/env python3
"""Build a Bend puzzle once and compare native CPU and GPU runtimes."""

import argparse
import ctypes as c
import os
from pathlib import Path
import shutil
from statistics import median
import subprocess
import sys
from tempfile import TemporaryDirectory
from time import perf_counter


def cuda_heap_limit():
    """Use 80% of free VRAM on the same visible CUDA device as Bend."""
    cuda = c.CDLL("libcuda.so.1")

    def check(function, *args):
        status = getattr(cuda, function)(*args)
        if status:
            raise RuntimeError(f"{function} failed (CUDA error {status})")

    device, context, free, total = c.c_int(), c.c_void_p(), c.c_size_t(), c.c_size_t()
    check("cuInit", 0)
    check("cuDeviceGet", c.byref(device), 0)
    check("cuDevicePrimaryCtxRetain", c.byref(context), device)
    try:
        check("cuCtxSetCurrent", context)
        try:
            check("cuMemGetInfo_v2", c.byref(free), c.byref(total))
        finally:
            check("cuCtxSetCurrent", None)
    finally:
        check("cuDevicePrimaryCtxRelease_v2", device)

    limit_mib = free.value * 80 // (100 * 1024**2)
    if limit_mib < 1:
        raise RuntimeError("not enough free CUDA VRAM for a GPU heap")
    return f"{limit_mib}MB"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("day", type=int, choices=range(1, 26), metavar="DAY")
    args = parser.parse_args()
    runs = 10
    cpu_count = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else os.cpu_count()
    if cpu_count is None or cpu_count < 2:
        parser.error("at least two available CPUs are required for the multi-threaded benchmark")

    root = Path(__file__).resolve().parents[1]
    source = f"src/day_{args.day:02}.bend"
    input_path = f"inputs/day{args.day:02}"
    for path in (source, input_path):
        if not (root / path).is_file():
            parser.error(f"missing {path}")
    bend = shutil.which("bend")
    if bend is None:
        parser.error("bend not found; install system Bend and run outside the Nix shell")

    env = os.environ.copy()
    env.pop("BENDRTS", None)  # Keep the three runtime configurations explicit.
    timings = []
    try:
        with TemporaryDirectory(prefix="aoc-bench-") as work:
            binary = Path(work) / "day"
            subprocess.run([bend, source, "-o", binary], cwd=root, env=env, check=True)
            if not binary.with_suffix(".gpu").is_file():
                raise RuntimeError("no GPU sidecar produced; check your GPU setup and the day's ! call sites")

            expected = None
            for threads, gpu in [(1, "off"), (cpu_count, "off"), (cpu_count, "on")]:
                if gpu == "on" and sys.platform.startswith("linux"):
                    gpu = cuda_heap_limit()
                    print(f"GPU heap limit: {gpu} (80% of free CUDA VRAM, rounded down)", file=sys.stderr)
                command = [binary, "+RTS", "--threads", str(threads), "--gpu", gpu]
                samples = []
                for run in range(runs + 1):  # First run warms up this mode.
                    start = perf_counter()
                    output = subprocess.run(command, cwd=root, env=env, check=True,
                                            stdout=subprocess.PIPE).stdout
                    elapsed = perf_counter() - start
                    if expected is None:
                        expected = output
                    elif output != expected:
                        raise RuntimeError(f"answer differs with --threads {threads} --gpu {gpu}")
                    if run:
                        samples.append(elapsed * 1000)
                timings.append(median(samples))
    except (OSError, RuntimeError, subprocess.CalledProcessError) as error:
        print(f"Benchmark failed: {error}", file=sys.stderr)
        return 1

    print(f"| Day | CPU (1 thread) | CPU ({cpu_count} threads) | GPU |")
    print("| --- | ---: | ---: | ---: |")
    print(f"| {args.day:02} | " + " | ".join(f"{ms:.3f} ms" for ms in timings) + " |")
    return 0


if __name__ == "__main__":
    sys.exit(main())
