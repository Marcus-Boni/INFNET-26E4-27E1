$ErrorActionPreference = "Stop"

$Workspace = (Get-Location).Path
$EvidDir = Join-Path $Workspace "evidencias"
$LogDir = Join-Path $Workspace "logs"
New-Item -ItemType Directory -Force -Path $EvidDir, $LogDir | Out-Null

function Invoke-HostLinuxScript([string]$Script) {
    return ($Script | docker run --rm -i --pid=host --privileged tp3-ubuntu-systemd:22.04 sh -c "tr -d '\r' | bash") -join "`n"
}

Write-Host "=== [Ex09] Containers, isolamento e monitoramento ==="
docker rm -f at-ex09-demo 2>$null | Out-Null
$cid9 = (docker run -d --name at-ex09-demo --rm python:3.11-slim sh -c "while true; do sleep 2; done").Trim()
$short9 = $cid9.Substring(0, 12)
Start-Sleep -Seconds 1

$ex09_ps = (docker ps --filter "name=at-ex09-demo" --format "table {{.ID}}\t{{.Image}}\t{{.Status}}\t{{.Names}}") -join "`n"
$ex09_host_pid = (docker inspect --format "{{.State.Pid}}" at-ex09-demo).Trim()
$ex09_top = (docker top at-ex09-demo -eo pid,ppid,user,stat,comm,args) -join "`n"

$ex09_host_inspect = Invoke-HostLinuxScript @"
echo '--- Host ps (containerd-shim e processo do container) ---'
ps -eo pid,ppid,user,stat,%cpu,%mem,cmd | grep -E 'PID|${ex09_host_pid}|containerd-shim.*${short9}' | grep -v grep
echo '--- Comparacao de Namespaces (Host PID 1 vs Container Host PID ${ex09_host_pid}) ---'
echo 'Host PID 1:'
ls -l /proc/1/ns | grep -E 'pid|mnt|net|uts|ipc|cgroup' | awk '{print `$9, `$10, `$11}'
echo 'Container Host PID ${ex09_host_pid}:'
ls -l /proc/${ex09_host_pid}/ns | grep -E 'pid|mnt|net|uts|ipc|cgroup' | awk '{print `$9, `$10, `$11}'
"@

# Controle via host: pause -> unpause -> stop
docker pause at-ex09-demo | Out-Null
Start-Sleep -Milliseconds 400
$ex09_paused = (docker ps --filter "name=at-ex09-demo" --format "table {{.ID}}\t{{.Status}}\t{{.Names}}") -join "`n"
$ex09_paused_cgroup = Invoke-HostLinuxScript "ps -p ${ex09_host_pid} -o pid,ppid,stat,wchan:20,cmd"

docker unpause at-ex09-demo | Out-Null
Start-Sleep -Milliseconds 400
$ex09_unpaused = (docker ps --filter "name=at-ex09-demo" --format "table {{.ID}}\t{{.Status}}\t{{.Names}}") -join "`n"

docker stop -t 2 at-ex09-demo | Out-Null
$ex09_after = (docker ps -a --filter "name=at-ex09-demo" --format "table {{.ID}}\t{{.Status}}\t{{.Names}}") -join "`n"

@"
================================================================================
EXERCICIO 9: CONTAINERS, ISOLAMENTO E MONITORAMENTO
================================================================================
`$ docker run -d --name at-ex09-demo --rm python:3.11-slim sh -c "while true; do sleep 2; done"
Container ID: $cid9
Host PID    : $ex09_host_pid

`$ docker ps --filter name=at-ex09-demo
$ex09_ps

`$ docker top at-ex09-demo -eo pid,ppid,user,stat,comm,args
$ex09_top

$ex09_host_inspect

# Controle do container a partir do host:
`$ docker pause at-ex09-demo
$ex09_paused
$ex09_paused_cgroup

`$ docker unpause at-ex09-demo
$ex09_unpaused

`$ docker stop at-ex09-demo
$ex09_after
(container encerrado e removido automaticamente via --rm)
"@ | Set-Content -Path (Join-Path $EvidDir "ex09_containers_isolamento.txt") -Encoding UTF8

Write-Host "=== [Ex12] Integracao total: Monte Carlo paralelo em Docker ==="
docker rm -f at-ex12-mc 2>$null | Out-Null
Remove-Item -Force (Join-Path $LogDir "montecarlo_docker.log") -ErrorAction SilentlyContinue

$ex12_img = (docker images at-montecarlo:latest --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}") -join "`n"
# 100 blocos x 1.000.000 amostras = 100.000.000 amostras (~6s em 4 workers) para monitoramento em tempo real no host
$cid12 = (docker run -d --name at-ex12-mc -v "${LogDir}:/logs" at-montecarlo:latest --mode parallel --workers 4 --n-tasks 100 --chunk-size 1000000 --async-tasks 24 --log-file /logs/montecarlo_docker.log).Trim()
$short12 = $cid12.Substring(0, 12)
Start-Sleep -Seconds 1

$ex12_host_pid = (docker inspect --format "{{.State.Pid}}" at-ex12-mc).Trim()
$ex12_top = (docker top at-ex12-mc -eo pid,ppid,stat,pcpu,pmem,rss,psr,comm,args) -join "`n"
$ex12_stats = (docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.PIDs}}" at-ex12-mc) -join "`n"

$ex12_host_ps = Invoke-HostLinuxScript @"
ps -eo pid,ppid,stat,%cpu,%mem,rss,psr,cmd | grep -E 'PID|containerd-shim.*${short12}|monte_carlo_pi' | grep -v grep
echo '--- Arvore de processos no host (pstree a partir do Main Host PID ${ex12_host_pid}) ---'
pstree -p ${ex12_host_pid} 2>/dev/null || true
"@

$rc12 = (docker wait at-ex12-mc).Trim()
$ex12_logs = (docker logs at-ex12-mc) -join "`n"
docker rm at-ex12-mc | Out-Null

# Benchmark rapido identico ao Ex11 (32M amostras) para comparacao direta nativo vs Docker
$ex12_bench = (docker run --rm -v "${LogDir}:/logs" at-montecarlo:latest --mode parallel --workers 4 --n-tasks 80 --chunk-size 400000 --async-tasks 24 --log-file /logs/montecarlo_docker_32m.log) -join "`n"

$logFile12 = Join-Path $LogDir "montecarlo_docker.log"
$logLines12 = Get-Content $logFile12
$logCount12 = $logLines12.Count
$logSize12 = (Get-Item $logFile12).Length
$logHead12 = ($logLines12 | Select-Object -First 6) -join "`n"
$logTail12 = ($logLines12 | Select-Object -Last 6) -join "`n"

@"
================================================================================
EXERCICIO 12: INTEGRACAO TOTAL - MONTE CARLO EM PYTHON, PARALELISMO E DOCKER
================================================================================
`$ docker images at-montecarlo:latest
$ex12_img

`$ docker run -d --name at-ex12-mc -v "`$PWD/logs:/logs" at-montecarlo:latest --mode parallel --workers 4 --n-tasks 100 --chunk-size 1000000 --async-tasks 24 --log-file /logs/montecarlo_docker.log
Container ID : $cid12
Main Host PID: $ex12_host_pid

# Monitoramento no host durante a simulacao Monte Carlo paralela:
`$ docker stats --no-stream at-ex12-mc
$ex12_stats

`$ docker top at-ex12-mc -eo pid,ppid,stat,pcpu,pmem,rss,psr,comm,args
$ex12_top

# Visao direta dos processos no namespace PID do host Linux (shim + main + 4 workers):
`$ ps -eo pid,ppid,stat,%cpu,%mem,rss,psr,cmd | grep -E 'containerd-shim|monte_carlo_pi'
$ex12_host_ps

# Saida final do container (exit code $rc12):
`$ docker logs at-ex12-mc
$ex12_logs

# Comparacao direta (mesmos 32.000.000 pontos do Ex11 em container Docker):
$ex12_bench

# Persistencia do log fora do container (volume montado no host):
Arquivo: logs/montecarlo_docker.log ($logCount12 linhas, $logSize12 bytes)

--- Primeiras 6 linhas ---
$logHead12

--- Ultimas 6 linhas ---
$logTail12
"@ | Set-Content -Path (Join-Path $EvidDir "ex12_montecarlo_docker.txt") -Encoding UTF8

Write-Host "=== Exercicios 9 e 12 concluidos com sucesso! ==="
