#!/usr/bin/env python3
"""
Assessment (AT) — Sistemas Operacionais com Linux e Python [26E4_2]
Exercícios 11 e 12: Aproximação de Pi por Monte Carlo (Serial e Paralelo)

Recursos implementados:
- Versão serial (processo único)
- Versão paralela com multiprocessing.Pool e particionamento em blocos (chunking)
  configurável via CLI (--n-tasks, --chunk-size, --samples, --workers)
- Logging contínuo em arquivo local com timestamp UTC, progresso da simulação e PID
- Execução concorrente de >= 20 tarefas assíncronas com asyncio simulando rotinas
  de monitoramento sem bloquear o cálculo CPU-bound
- Comparação explícita de tempo wall-clock, speedup e estimativa de Pi
"""

from __future__ import annotations

import argparse
import asyncio
from datetime import datetime, timezone
import math
import multiprocessing as mp
import os
from pathlib import Path
import random
import threading
import time
from typing import Any, Dict, List, Tuple


def _utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"


def monte_carlo_chunk(args: Tuple[int, int, int]) -> Tuple[int, int, int, int]:
    """Executa um bloco (chunk) com `samples_partial` iterações de Monte Carlo.

    Retorna: (task_id, hits, samples_partial, worker_pid)
    """
    task_id, samples_partial, seed = args
    rng = random.Random(seed)
    uniform = rng.uniform
    hits = 0
    for _ in range(samples_partial):
        x = uniform(-1.0, 1.0)
        y = uniform(-1.0, 1.0)
        if x * x + y * y <= 1.0:
            hits += 1
    return task_id, hits, samples_partial, os.getpid()


def run_serial(total_samples: int, seed: int) -> Dict[str, Any]:
    """Versão serial: executa todas as amostras em um único processo."""
    t0 = time.perf_counter()
    _, hits, n, pid = monte_carlo_chunk((0, total_samples, seed))
    elapsed = time.perf_counter() - t0
    pi_est = 4.0 * hits / n
    return {
        "mode": "serial",
        "pid": pid,
        "samples": n,
        "hits": hits,
        "pi": pi_est,
        "abs_error": abs(pi_est - math.pi),
        "wall_seconds": elapsed,
    }


def _build_chunks(total_samples: int, n_tasks: int, base_seed: int) -> List[Tuple[int, int, int]]:
    """Divide `total_samples` em exatamente `n_tasks` blocos balanceados."""
    base = total_samples // n_tasks
    remainder = total_samples % n_tasks
    tasks: List[Tuple[int, int, int]] = []
    for i in range(n_tasks):
        samples_partial = base + (1 if i < remainder else 0)
        tasks.append((i + 1, samples_partial, base_seed + (i + 1) * 7919))
    return tasks


def _write_log_line(log_fp, lock: threading.Lock, message: str) -> None:
    with lock:
        log_fp.write(message + "\n")
        log_fp.flush()


async def _async_monitor_routine(
    monitor_id: int,
    state: Dict[str, Any],
    stop_event: asyncio.Event,
    log_fp,
    log_lock: threading.Lock,
    interval: float,
) -> Dict[str, Any]:
    """Tarefa assíncrona de monitoramento que roda em paralelo ao cálculo CPU-bound."""
    ticks = 0
    max_jitter_ms = 0.0
    writer_pid = os.getpid()

    while not stop_event.is_set():
        t_sched = time.perf_counter()
        try:
            await asyncio.wait_for(stop_event.wait(), timeout=interval)
            break
        except asyncio.TimeoutError:
            pass
        actual_dt = time.perf_counter() - t_sched
        jitter_ms = max(0.0, (actual_dt - interval) * 1000.0)
        if jitter_ms > max_jitter_ms:
            max_jitter_ms = jitter_ms
        ticks += 1

        # Registra telemetria periódica dos monitores assíncronos no arquivo de log
        if monitor_id <= 4 and ticks % 2 == 1:
            done = state["completed_tasks"]
            total = state["n_tasks"]
            pct = (done / total * 100.0) if total else 0.0
            _write_log_line(
                log_fp,
                log_lock,
                f"[{_utc_now()}] [ASYNC_MONITOR#{monitor_id:02d}] writer_pid={writer_pid} "
                f"progress={done}/{total} ({pct:5.1f}%) ticks={ticks} "
                f"event_loop_jitter_ms={jitter_ms:.2f}",
            )

    return {
        "monitor_id": monitor_id,
        "ticks": ticks,
        "max_jitter_ms": max_jitter_ms,
    }


def _execute_pool_blocking(
    tasks: List[Tuple[int, int, int]],
    workers: int,
    pool_chunksize: int,
    state: Dict[str, Any],
    log_fp,
    log_lock: threading.Lock,
) -> Tuple[int, int, List[int]]:
    """Coordena o multiprocessing.Pool e escreve progresso contínuo no log."""
    total_hits = 0
    total_done_samples = 0
    worker_pids = set()
    writer_pid = os.getpid()
    n_tasks = len(tasks)

    with mp.Pool(processes=workers) as pool:
        for task_id, hits, samples_partial, wpid in pool.imap_unordered(
            monte_carlo_chunk, tasks, chunksize=pool_chunksize
        ):
            total_hits += hits
            total_done_samples += samples_partial
            worker_pids.add(wpid)
            state["completed_tasks"] += 1
            state["completed_samples"] = total_done_samples
            pct = (state["completed_tasks"] / n_tasks) * 100.0
            partial_pi = 4.0 * total_hits / total_done_samples

            _write_log_line(
                log_fp,
                log_lock,
                f"[{_utc_now()}] [POOL_PROGRESS] writer_pid={writer_pid} worker_pid={wpid} "
                f"task={task_id:03d}/{n_tasks:03d} ({pct:5.1f}%) "
                f"samples_partial={samples_partial} acc_samples={total_done_samples} "
                f"pi_partial={partial_pi:.6f}",
            )

    return total_hits, total_done_samples, sorted(worker_pids)


async def run_parallel_async(
    total_samples: int,
    workers: int,
    n_tasks: int,
    pool_chunksize: int,
    async_tasks_count: int,
    monitor_interval: float,
    log_file: Path,
    seed: int,
) -> Dict[str, Any]:
    """Versão paralela com multiprocessing.Pool + logging contínuo + tarefas asyncio."""
    log_file.parent.mkdir(parents=True, exist_ok=True)
    tasks = _build_chunks(total_samples, n_tasks, seed)
    state: Dict[str, Any] = {
        "n_tasks": n_tasks,
        "completed_tasks": 0,
        "completed_samples": 0,
    }
    log_lock = threading.Lock()
    stop_event = asyncio.Event()
    main_pid = os.getpid()

    t0 = time.perf_counter()
    with log_file.open("w", encoding="utf-8") as log_fp:
        _write_log_line(
            log_fp,
            log_lock,
            f"[{_utc_now()}] [START] writer_pid={main_pid} mode=parallel "
            f"total_samples={total_samples} workers={workers} n_tasks={n_tasks} "
            f"samples_partial={tasks[0][1]} pool_chunksize={pool_chunksize} "
            f"async_tasks={async_tasks_count}",
        )

        # Dispara >= 20 tarefas assíncronas concorrentes de monitoramento
        monitors = [
            asyncio.create_task(
                _async_monitor_routine(
                    monitor_id=i + 1,
                    state=state,
                    stop_event=stop_event,
                    log_fp=log_fp,
                    log_lock=log_lock,
                    interval=monitor_interval + (i % 5) * 0.02,
                )
            )
            for i in range(async_tasks_count)
        ]

        # Executa o Pool em thread auxiliar para não bloquear o event loop asyncio
        total_hits, done_samples, worker_pids = await asyncio.to_thread(
            _execute_pool_blocking,
            tasks,
            workers,
            pool_chunksize,
            state,
            log_fp,
            log_lock,
        )

        stop_event.set()
        monitor_stats = await asyncio.gather(*monitors)

        elapsed = time.perf_counter() - t0
        pi_est = 4.0 * total_hits / done_samples
        total_ticks = sum(m["ticks"] for m in monitor_stats)
        max_jitter = max((m["max_jitter_ms"] for m in monitor_stats), default=0.0)

        _write_log_line(
            log_fp,
            log_lock,
            f"[{_utc_now()}] [FINISH] writer_pid={main_pid} progress=100.0% "
            f"pi_est={pi_est:.8f} wall_seconds={elapsed:.4f} "
            f"worker_pids={worker_pids} async_tasks={async_tasks_count} "
            f"async_total_ticks={total_ticks}",
        )

    return {
        "mode": "parallel",
        "main_pid": main_pid,
        "worker_pids": worker_pids,
        "workers": workers,
        "n_tasks": n_tasks,
        "samples_partial": tasks[0][1],
        "pool_chunksize": pool_chunksize,
        "samples": done_samples,
        "hits": total_hits,
        "pi": pi_est,
        "abs_error": abs(pi_est - math.pi),
        "wall_seconds": elapsed,
        "async_tasks": async_tasks_count,
        "async_total_ticks": total_ticks,
        "async_max_jitter_ms": max_jitter,
        "log_file": str(log_file),
    }


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Aproximação de Pi via Monte Carlo (Serial e Paralelo com chunking, log contínuo e asyncio)."
    )
    parser.add_argument(
        "--mode",
        choices=["serial", "parallel", "both"],
        default="both",
        help="Modo de execução (default: both).",
    )
    parser.add_argument(
        "--samples",
        type=int,
        default=None,
        help="Total de amostras. Se omitido, calcula n_tasks * chunk_size.",
    )
    parser.add_argument(
        "--workers",
        type=int,
        default=min(4, os.cpu_count() or 2),
        help="Número de processos workers no multiprocessing.Pool (default: min(4, CPUs)).",
    )
    parser.add_argument(
        "--n-tasks",
        type=int,
        default=80,
        help="Número de blocos/tarefas em que o trabalho é particionado (default: 80).",
    )
    parser.add_argument(
        "--chunk-size",
        type=int,
        default=300_000,
        help="Tamanho do bloco em iterações (samples_partial) quando --samples não é especificado (default: 300000).",
    )
    parser.add_argument(
        "--pool-chunksize",
        type=int,
        default=1,
        help="Parâmetro chunksize interno do Pool.imap_unordered para envio IPC (default: 1).",
    )
    parser.add_argument(
        "--async-tasks",
        type=int,
        default=24,
        help="Número de tarefas assíncronas asyncio concorrentes (mínimo 20; default: 24).",
    )
    parser.add_argument(
        "--monitor-interval",
        type=float,
        default=0.20,
        help="Intervalo base (segundos) do asyncio.sleep nas tarefas de monitoramento (default: 0.20).",
    )
    parser.add_argument(
        "--log-file",
        type=str,
        default="logs/montecarlo_exec.log",
        help="Caminho do arquivo de log contínuo (default: logs/montecarlo_exec.log).",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=42,
        help="Semente pseudoaleatória base para reprodutibilidade (default: 42).",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    if args.async_tasks < 20:
        raise SystemExit("Erro: --async-tasks deve ser no mínimo 20 conforme especificação.")
    if args.n_tasks < 1 or args.chunk_size < 1 or args.workers < 1:
        raise SystemExit("Erro: --n-tasks, --chunk-size e --workers devem ser >= 1.")

    total_samples = args.samples if args.samples is not None else args.n_tasks * args.chunk_size
    samples_partial = total_samples // args.n_tasks

    print("=" * 78)
    print("SIMULAÇÃO MONTE CARLO — APROXIMAÇÃO DE PI (PYTHON MULTIPROCESSING + ASYNCIO)")
    print("=" * 78)
    print(
        f"Host PID: {os.getpid()} | CPUs visíveis: {os.cpu_count()} | "
        f"Modo: {args.mode} | Total amostras: {total_samples:,}"
    )
    print(
        f"Chunking: n_tasks={args.n_tasks}, samples_partial={samples_partial:,}, "
        f"workers={args.workers}, async_tasks={args.async_tasks}"
    )
    print("-" * 78)

    serial_res: Dict[str, Any] | None = None
    parallel_res: Dict[str, Any] | None = None

    if args.mode in ("serial", "both"):
        print("[1] Executando versão SERIAL (1 processo)...", flush=True)
        serial_res = run_serial(total_samples=total_samples, seed=args.seed)
        print(
            f"    -> Serial concluído | PID={serial_res['pid']} | "
            f"Pi={serial_res['pi']:.8f} (erro={serial_res['abs_error']:.2e}) | "
            f"Tempo={serial_res['wall_seconds']:.4f} s",
            flush=True,
        )

    if args.mode in ("parallel", "both"):
        step_label = "[2]" if args.mode == "both" else "[1]"
        print(
            f"{step_label} Executando versão PARALELA ({args.workers} workers, "
            f"{args.n_tasks} blocos, {args.async_tasks} tasks asyncio)...",
            flush=True,
        )
        parallel_res = asyncio.run(
            run_parallel_async(
                total_samples=total_samples,
                workers=args.workers,
                n_tasks=args.n_tasks,
                pool_chunksize=args.pool_chunksize,
                async_tasks_count=args.async_tasks,
                monitor_interval=args.monitor_interval,
                log_file=Path(args.log_file),
                seed=args.seed,
            )
        )
        print(
            f"    -> Paralelo concluído | Main PID={parallel_res['main_pid']} | "
            f"Worker PIDs={parallel_res['worker_pids']} | "
            f"Pi={parallel_res['pi']:.8f} (erro={parallel_res['abs_error']:.2e}) | "
            f"Tempo={parallel_res['wall_seconds']:.4f} s",
            flush=True,
        )
        print(
            f"    -> Asyncio: {parallel_res['async_tasks']} tasks concorrentes | "
            f"Total ticks={parallel_res['async_total_ticks']} | "
            f"Max jitter={parallel_res['async_max_jitter_ms']:.2f} ms | "
            f"Log={parallel_res['log_file']}",
            flush=True,
        )

    if serial_res and parallel_res:
        speedup = serial_res["wall_seconds"] / parallel_res["wall_seconds"]
        efficiency = (speedup / parallel_res["workers"]) * 100.0
        print("-" * 78)
        print("COMPARAÇÃO EXPLÍCITA — SERIAL vs. PARALELO")
        print(f"  Pi real (math.pi)  : {math.pi:.8f}")
        print(
            f"  Serial   (1 proc)  : Pi = {serial_res['pi']:.8f} | "
            f"Wall-clock = {serial_res['wall_seconds']:.4f} s"
        )
        print(
            f"  Paralelo ({parallel_res['workers']} procs) : Pi = {parallel_res['pi']:.8f} | "
            f"Wall-clock = {parallel_res['wall_seconds']:.4f} s"
        )
        print(f"  Speedup obtido     : {speedup:.2f}x (eficiência: {efficiency:.1f}%)")
    print("=" * 78)


if __name__ == "__main__":
    main()
