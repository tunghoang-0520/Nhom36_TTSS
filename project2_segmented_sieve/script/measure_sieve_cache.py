"""Measure the report's cache experiment on 64-bit Windows with MinGW g++."""
import argparse
import csv
import ctypes as ct
import json
import os
import platform
import random
import struct
import subprocess
import tempfile
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
N = 50_000_000
COUNT = 3_001_134
SIZES_KIB = (8, 16, 24, 32, 40, 48, 64, 128, 256, 512, 1024, 2048)
OMP_SIZES_KIB = (16, 24, 32, 40, 48, 64)
RUNS = 9
SEED = 36
FLAGS = ["-std=c++17", "-O2", "-fopenmp", "-Wall", "-Wextra"]
SEQ_FILE = "sieve_cache_seq.csv"
OMP_FILE = "sieve_cache_omp8.csv"


def cpu_classes(kernel):
    # RelationProcessorCore, Windows x64. Only use CPUs available to this process.
    get_info = kernel.GetLogicalProcessorInformationEx
    get_info.argtypes = [ct.c_int, ct.c_void_p, ct.POINTER(ct.c_ulong)]
    length = ct.c_ulong()
    get_info(0, None, ct.byref(length))
    data = ct.create_string_buffer(length.value)
    if not get_info(0, data, ct.byref(length)):
        raise ct.WinError()
    process_mask, system_mask = ct.c_size_t(), ct.c_size_t()
    kernel.GetProcessAffinityMask.argtypes = [ct.c_void_p, ct.POINTER(ct.c_size_t), ct.POINTER(ct.c_size_t)]
    if not kernel.GetProcessAffinityMask(kernel.GetCurrentProcess(),
                                         ct.byref(process_mask), ct.byref(system_mask)):
        raise ct.WinError()
    offset, classes = 0, {}
    while offset < length.value:
        size, _, efficiency = struct.unpack_from("<IBB", data, offset + 4)
        mask, group = struct.unpack_from("<QH", data, offset + 32)
        if group != 0:
            raise ValueError("Only a single Windows processor group is supported.")
        for cpu in range(64):
            if mask & process_mask.value & (1 << cpu):
                classes[cpu] = efficiency
        offset += size
    return classes, process_mask.value


def measure(exe, kernel, base_mask, jobs):
    rng = random.Random(SEED)
    set_mask = kernel.SetProcessAffinityMask
    set_mask.argtypes = (ct.c_void_p, ct.c_size_t)
    process = kernel.GetCurrentProcess()
    try:
        for run in range(RUNS + 1):
            rng.shuffle(jobs)
            for order, (kind, cpu, kib) in enumerate(jobs, 1):
                if kind == "OpenMP":
                    args = ["segmented_omp", str(N), str(kib * 1024), "8"]
                else:
                    # The new process inherits the launcher's affinity mask.
                    if not set_mask(process, 1 << cpu):
                        raise ct.WinError()
                    args = ["segmented_seq", str(N), str(kib * 1024)]
                result = subprocess.check_output([str(exe), *args], text=True)
                count, setup, compute, io, total = result.strip().split(",")
                if int(count) != COUNT or not 0 < float(compute) < float("inf"):
                    raise RuntimeError(result)
                if run:  # Exclude the warm-up round.
                    yield run, order, kind, cpu, N, kib * 1024, count, setup, compute, io, total
            print(f"Round {run}/{RUNS} verified", flush=True)
    finally:
        if not set_mask(process, base_mask):
            raise ct.WinError()


def write_csv(path, rows):
    with path.open("x", encoding="utf-8", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow("run order core cpu n segment_size prime_count setup_ms compute_ms io_ms total_ms".split())
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "build/cache")
    parser.add_argument("--p-cpu", type=int, default=2)
    parser.add_argument("--e-cpu", type=int, default=8)
    parser.add_argument("--list-cpus", action="store_true", help="Show Windows efficiency classes and exit")
    args = parser.parse_args()
    if os.name != "nt" or ct.sizeof(ct.c_void_p) != 8:
        parser.error("Measurements require 64-bit Windows and 64-bit Python.")
    kernel = ct.WinDLL("kernel32", use_last_error=True)
    kernel.GetCurrentProcess.restype = ct.c_void_p
    classes, mask = cpu_classes(kernel)
    if args.list_cpus:
        for value in sorted(set(classes.values()), reverse=True):
            print("EfficiencyClass", value, "logical CPUs:", *(k for k, v in classes.items() if v == value))
        return
    if (args.p_cpu not in classes or args.e_cpu not in classes
            or classes[args.p_cpu] <= classes[args.e_cpu]):
        parser.error("Use --list-cpus and select two classes with --p-cpu and --e-cpu (P > E).")
    out = args.output
    if any((out / name).exists() for name in (SEQ_FILE, OMP_FILE, "environment.json")):
        parser.error("Previous measurements exist. Choose another --output directory.")
    info = dict(start=datetime.now().astimezone().isoformat(), os=platform.platform(),
                python=platform.python_version(), cpu_classes=classes, p_cpu=args.p_cpu,
                e_cpu=args.e_cpu, seed=SEED, rounds=RUNS, flags=FLAGS,
                compiler=subprocess.check_output(["g++", "--version"], text=True).splitlines()[0],
                threads_requested=8, schedule="dynamic",
                omp_env={key: os.environ.get(key) for key in
                         ("OMP_DYNAMIC", "OMP_THREAD_LIMIT", "OMP_PROC_BIND", "OMP_PLACES", "GOMP_CPU_AFFINITY")})
    with tempfile.TemporaryDirectory() as tmp:
        exe = Path(tmp) / "sieve.exe"
        subprocess.run(["g++", *FLAGS, "script/benchmark_sieve.cpp", "src/sieve_basic.cpp",
                        "src/sieve_seq.cpp", "src/sieve_omp.cpp", "-o", str(exe)], cwd=ROOT, check=True)
        print("Sequential (P and E)")
        jobs = [(kind, cpu, size) for kind, cpu in (("P", args.p_cpu), ("E", args.e_cpu))
                for size in SIZES_KIB]
        seq = list(measure(exe, kernel, mask, jobs))
        print("OpenMP (8 threads, dynamic)")
        omp = list(measure(exe, kernel, mask, [("OpenMP", "auto", s) for s in OMP_SIZES_KIB]))
    out.mkdir(parents=True, exist_ok=True)
    write_csv(out / SEQ_FILE, seq)
    write_csv(out / OMP_FILE, omp)
    with (out / "environment.json").open("x", encoding="utf-8") as f:
        json.dump(info, f, indent=2)
    print(f"Wrote {len(seq)} + {len(omp)} measurements to {out}")


if __name__ == "__main__":
    main()
