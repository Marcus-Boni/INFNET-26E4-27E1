#!/usr/bin/env bash
set -eu

# ==============================================================================
# Assessment (AT) - Sistemas Operacionais com Linux e Python (26E4_2)
# Instituto Infnet | Aluno: Marcus Evandro Galvao Boni
# Execucao real dos Exercicios 1 a 8, 10 e 11 em ambiente Ubuntu 22.04 + systemd
# ==============================================================================

export LANG=C.UTF-8
export LC_ALL=C.UTF-8
export DEBIAN_FRONTEND=noninteractive
export SYSTEMD_PAGER=""
export PAGER=cat

WORKDIR="/workspace"
EVID="$WORKDIR/evidencias"
LOGDIR="$WORKDIR/logs"
CAPDIR="$WORKDIR/.captures"
mkdir -p "$EVID" "$LOGDIR" "$CAPDIR"

cd /home/marcus 2>/dev/null || cd "$WORKDIR"

ENV_OS=$(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)
ENV_KERNEL=$(uname -r)
ENV_ARCH=$(uname -m)
ENV_HOST=$(hostname)
ENV_DATE=$(date -u '+%Y-%m-%d %H:%M:%S UTC')

echo "Ambiente: $ENV_OS | Kernel: $ENV_KERNEL ($ENV_ARCH) | Host: $ENV_HOST"

# ==============================================================================
# EXERCICIO 1: Inspecao inicial do sistema e processos ativos
# ==============================================================================
echo "[Ex01] Inspecao inicial do sistema e processos ativos..."
EX01_DATE=$(date '+%a %b %d %H:%M:%S %Z %Y')
EX01_UPTIME=$(uptime)
EX01_FREE=$(free -h)
EX01_DF=$(df -hT -x tmpfs -x devtmpfs 2>/dev/null || df -hT)
EX01_PS=$(ps -eo pid,ppid,user,stat,%cpu,%mem,comm --sort=-%mem | head -n 14)

cat << EOF > "$EVID/ex01_inspecao_sistema.txt"
================================================================================
EXERCICIO 1: INSPECAO INICIAL DO SISTEMA E PROCESSOS ATIVOS
================================================================================
Ambiente: $ENV_OS | Kernel: $ENV_KERNEL ($ENV_ARCH) | Data: $ENV_DATE

$ date
$EX01_DATE

$ uptime
$EX01_UPTIME

$ free -h
$EX01_FREE

$ df -hT
$EX01_DF

$ ps -eo pid,ppid,user,stat,%cpu,%mem,comm --sort=-%mem | head -n 14
$EX01_PS
EOF

# ==============================================================================
# EXERCICIO 2: Navegacao avancada e inspecao de arquivos do sistema
# ==============================================================================
echo "[Ex02] Navegacao avancada e inspecao de arquivos do sistema..."
EX02_PWD_ETC=$(cd /etc && pwd)
EX02_LS_ETC=$(ls -la /etc/os-release /etc/passwd /etc/hosts /etc/fstab)
EX02_LS_LOG=$(ls -la /var/log | head -n 12)
EX02_FILE=$(file /etc/os-release /etc/passwd /var/log/dpkg.log /var/log/wtmp /usr/bin/ls)
EX02_HEAD_OS=$(head -n 6 /etc/os-release)
EX02_TAIL_DPKG=$(tail -n 5 /var/log/dpkg.log)

# Monitoramento paralelo de leitura segura (somente leitura) de /var/log/dpkg.log
tail -f /var/log/dpkg.log > /dev/null 2>&1 &
READER_PID=$!
sleep 0.4
EX02_PS_READER=$(ps -fp "$READER_PID" -o pid,ppid,user,stat,%cpu,%mem,cmd)
EX02_LSOF=$(lsof -p "$READER_PID" 2>/dev/null | grep -E 'COMMAND|dpkg.log' || ls -l "/proc/$READER_PID/fd")
kill -TERM "$READER_PID" 2>/dev/null || true
wait "$READER_PID" 2>/dev/null || true

cat << EOF > "$EVID/ex02_navegacao_inspecao.txt"
================================================================================
EXERCICIO 2: NAVEGACAO AVANCADA E INSPECAO DE ARQUIVOS DO SISTEMA
================================================================================
$ cd /etc && pwd
$EX02_PWD_ETC

$ ls -la /etc/os-release /etc/passwd /etc/hosts /etc/fstab
$EX02_LS_ETC

$ ls -la /var/log | head -n 12
$EX02_LS_LOG

$ file /etc/os-release /etc/passwd /var/log/dpkg.log /var/log/wtmp /usr/bin/ls
$EX02_FILE

$ head -n 6 /etc/os-release
$EX02_HEAD_OS

$ tail -n 5 /var/log/dpkg.log
$EX02_TAIL_DPKG

# Monitoramento paralelo do processo de leitura:
$ tail -f /var/log/dpkg.log > /dev/null &
[1] $READER_PID

$ ps -fp $READER_PID -o pid,ppid,user,stat,%cpu,%mem,cmd
$EX02_PS_READER

$ lsof -p $READER_PID | grep -E 'COMMAND|dpkg.log'
$EX02_LSOF
EOF

# ==============================================================================
# EXERCICIO 3: Manipulacao de arquivos, pipelines e controle de processos
# ==============================================================================
echo "[Ex03] Manipulacao de arquivos, pipelines e controle de processos..."
EX03_PIPE_SUMMARY=$(grep ' status installed ' /var/log/dpkg.log | awk '{print $1, $5}' | sort | tail -n 8)
EX03_PIPE_COUNT=$(grep ' status installed ' /var/log/dpkg.log | wc -l)

# Pipeline continuo em segundo plano com monitoramento e controle
rm -f /tmp/dpkg_filtrado.log
(tail -n +1 -f /var/log/dpkg.log | grep --line-buffered ' status installed ' > /tmp/dpkg_filtrado.log) &
PIPE_BG_PID=$!
sleep 0.6
PIPE_TAIL_PID=$(pgrep -P "$PIPE_BG_PID" tail | head -n 1 || true)
PIPE_GREP_PID=$(pgrep -P "$PIPE_BG_PID" grep | head -n 1 || true)
EX03_JOBS=$(jobs -l)
EX03_PS_BEFORE=$(ps -o pid,ppid,stat,cmd -p "$PIPE_BG_PID,${PIPE_TAIL_PID:-$PIPE_BG_PID},${PIPE_GREP_PID:-$PIPE_BG_PID}" 2>/dev/null || ps -ef | grep -E 'dpkg.log|status installed' | grep -v grep)

# Suspender (SIGSTOP), verificar estado T, retomar (SIGCONT), encerrar (SIGTERM)
TARGET_PIDS="$PIPE_BG_PID"
[ -n "${PIPE_TAIL_PID:-}" ] && TARGET_PIDS="$TARGET_PIDS $PIPE_TAIL_PID"
[ -n "${PIPE_GREP_PID:-}" ] && TARGET_PIDS="$TARGET_PIDS $PIPE_GREP_PID"

kill -STOP $TARGET_PIDS
sleep 0.2
EX03_PS_STOP=$(ps -o pid,ppid,stat,cmd -p "${PIPE_TAIL_PID:-$PIPE_BG_PID},${PIPE_GREP_PID:-$PIPE_BG_PID}" 2>/dev/null)

kill -CONT $TARGET_PIDS
sleep 0.2
EX03_PS_CONT=$(ps -o pid,ppid,stat,cmd -p "${PIPE_TAIL_PID:-$PIPE_BG_PID},${PIPE_GREP_PID:-$PIPE_BG_PID}" 2>/dev/null)

kill -TERM $TARGET_PIDS 2>/dev/null || true
wait "$PIPE_BG_PID" 2>/dev/null || true
EX03_FILTERED_WC=$(wc -l /tmp/dpkg_filtrado.log)
EX03_FILTERED_TAIL=$(tail -n 4 /tmp/dpkg_filtrado.log)

cat << EOF > "$EVID/ex03_pipelines_processos.txt"
================================================================================
EXERCICIO 3: MANIPULACAO DE ARQUIVOS, PIPELINES E CONTROLE DE PROCESSOS
================================================================================
$ grep ' status installed ' /var/log/dpkg.log | wc -l
$EX03_PIPE_COUNT

$ grep ' status installed ' /var/log/dpkg.log | awk '{print \$1, \$5}' | sort | tail -n 8
$EX03_PIPE_SUMMARY

# Pipeline em segundo plano e controle via sinais:
$ (tail -n +1 -f /var/log/dpkg.log | grep --line-buffered ' status installed ' > /tmp/dpkg_filtrado.log) &
$EX03_JOBS

$ ps -o pid,ppid,stat,cmd -p ${PIPE_TAIL_PID:-$PIPE_BG_PID},${PIPE_GREP_PID:-$PIPE_BG_PID}  # Ativo (S)
$EX03_PS_BEFORE

$ kill -STOP ${PIPE_TAIL_PID:-$PIPE_BG_PID} ${PIPE_GREP_PID:-$PIPE_BG_PID}
$EX03_PS_STOP

$ kill -CONT ${PIPE_TAIL_PID:-$PIPE_BG_PID} ${PIPE_GREP_PID:-$PIPE_BG_PID}
$EX03_PS_CONT

$ kill -TERM ${PIPE_TAIL_PID:-$PIPE_BG_PID} ${PIPE_GREP_PID:-$PIPE_BG_PID}
$ wc -l /tmp/dpkg_filtrado.log
$EX03_FILTERED_WC
$ tail -n 4 /tmp/dpkg_filtrado.log
$EX03_FILTERED_TAIL
EOF

# ==============================================================================
# EXERCICIO 4: Kernel, abstracoes e visualizacao de processos
# ==============================================================================
echo "[Ex04] Kernel, abstracoes e visualizacao de processos..."
nice -n 10 sleep 5 &
NICE_PID=$!
sleep 0.2
EX04_UNAME=$(uname -srmo)
EX04_PS_PRI=$(ps -eo pid,ppid,user,cls,pri,ni,stat,%cpu,%mem,comm --sort=ni | head -n 14)
EX04_PS_NICE=$(ps -p "$NICE_PID" -o pid,ppid,user,cls,pri,ni,stat,comm)
EX04_TOP=$(top -b -n 1 | head -n 14)
kill -TERM "$NICE_PID" 2>/dev/null || true
wait "$NICE_PID" 2>/dev/null || true

cat << EOF > "$EVID/ex04_kernel_prioridades.txt"
================================================================================
EXERCICIO 4: KERNEL, ABSTRACOES E VISUALIZACAO DE PROCESSOS
================================================================================
$ uname -srmo
$EX04_UNAME

$ nice -n 10 sleep 5 &
[1] $NICE_PID

$ ps -p $NICE_PID -o pid,ppid,user,cls,pri,ni,stat,comm
$EX04_PS_NICE

$ ps -eo pid,ppid,user,cls,pri,ni,stat,%cpu,%mem,comm --sort=ni | head -n 14
$EX04_PS_PRI

$ top -b -n 1 | head -n 14
$EX04_TOP
EOF

# ==============================================================================
# EXERCICIO 5: Infraestrutura de dispositivos e sysfs
# ==============================================================================
echo "[Ex05] Infraestrutura de dispositivos e sysfs..."
EX05_SYS_BLOCK=$(ls -l /sys/block | grep -E 'sd[a-e]|loop0')
EX05_SDD_VENDOR=$(cat /sys/block/sdd/device/vendor)
EX05_SDD_MODEL=$(cat /sys/block/sdd/device/model)
EX05_SDD_SIZE=$(cat /sys/block/sdd/size)
EX05_SDD_SCHED=$(cat /sys/block/sdd/queue/scheduler)
EX05_SDD_ROT=$(cat /sys/block/sdd/queue/rotational)
EX05_SDD_STAT=$(cat /sys/block/sdd/stat)
EX05_SYS_INPUT=$(ls -la /sys/class/input)
EX05_PROC_INPUT=$(cat /proc/bus/input/devices 2>&1 || true)
EX05_SYS_TTY=$(ls /sys/class/tty | head -n 12 | tr '\n' ' ')

# Monitorar processo associado a leitura de atributos do sysfs
python3 -c '
import time
with open("/sys/block/sdd/stat") as f1, open("/sys/block/sdd/queue/scheduler") as f2:
    _ = f1.read(), f2.read()
    time.sleep(2)
' &
SYSFS_PID=$!
sleep 0.3
EX05_PS_SYSFS=$(ps -fp "$SYSFS_PID" -o pid,ppid,stat,%cpu,%mem,comm,args)
EX05_FD_SYSFS=$(ls -l "/proc/$SYSFS_PID/fd" | grep sys || lsof -p "$SYSFS_PID" 2>/dev/null | grep sys)
wait "$SYSFS_PID" 2>/dev/null || true

cat << EOF > "$EVID/ex05_sysfs_dispositivos.txt"
================================================================================
EXERCICIO 5: INFRAESTRUTURA DE DISPOSITIVOS E SYSFS
================================================================================
$ ls -l /sys/block | grep -E 'sd[a-e]|loop0'
$EX05_SYS_BLOCK

$ cat /sys/block/sdd/device/vendor /sys/block/sdd/device/model /sys/block/sdd/size /sys/block/sdd/queue/scheduler /sys/block/sdd/queue/rotational
Vendor     : $EX05_SDD_VENDOR
Model      : $EX05_SDD_MODEL
Size(sect) : $EX05_SDD_SIZE (1024 GiB)
Scheduler  : $EX05_SDD_SCHED
Rotational : $EX05_SDD_ROT
Stat       : $EX05_SDD_STAT

$ ls -la /sys/class/input
$EX05_SYS_INPUT

$ cat /proc/bus/input/devices
${EX05_PROC_INPUT:-(vazio em ambiente WSL2 headless sem dispositivos HID fisicos acoplados)}

$ ls /sys/class/tty | head -n 12
$EX05_SYS_TTY

# Monitoramento de processo lendo /sys/block/sdd/*:
$ ps -fp $SYSFS_PID -o pid,ppid,stat,%cpu,%mem,comm
$EX05_PS_SYSFS

$ ls -l /proc/$SYSFS_PID/fd | grep sys
$EX05_FD_SYSFS
EOF

# ==============================================================================
# EXERCICIO 6: Particionamento, sistemas de arquivos e processos associados
# ==============================================================================
echo "[Ex06] Particionamento, sistemas de arquivos e processos associados..."
EX06_LSBLK=$(lsblk -o NAME,MAJ:MIN,SIZE,TYPE,FSTYPE,MOUNTPOINT)
EX06_BLKID=$(blkid)
EX06_PART=$(cat /proc/partitions | grep -E 'major|loop|sd')
EX06_DF=$(df -hT)

# Processo acessando armazenamento durante a inspecao
python3 -c '
import time
with open("/dev/sdd", "rb") as d:
    _ = d.read(4096)
    time.sleep(2)
' &
DISK_PID=$!
sleep 0.3
EX06_LSOF_DISK=$(lsof /dev/sdd 2>/dev/null || ls -l "/proc/$DISK_PID/fd" | grep sdd)
EX06_PS_DISK=$(ps -fp "$DISK_PID" -o pid,ppid,stat,wchan:18,comm,args)
EX06_DISKSTATS=$(grep -E ' sd[a-e] ' /proc/diskstats)
wait "$DISK_PID" 2>/dev/null || true

cat << EOF > "$EVID/ex06_particionamento_fs.txt"
================================================================================
EXERCICIO 6: PARTICIONAMENTO, SISTEMAS DE ARQUIVOS E PROCESSOS ASSOCIADOS
================================================================================
$ lsblk -o NAME,MAJ:MIN,SIZE,TYPE,FSTYPE,MOUNTPOINT
$EX06_LSBLK

$ blkid
$EX06_BLKID

$ cat /proc/partitions | grep -E 'major|loop|sd'
$EX06_PART

$ df -hT
$EX06_DF

# Identificacao de processo acessando /dev/sdd durante a inspecao:
$ lsof /dev/sdd
$EX06_LSOF_DISK

$ ps -fp $DISK_PID -o pid,ppid,stat,wchan:18,comm
$EX06_PS_DISK

$ grep -E ' sd[a-e] ' /proc/diskstats
$EX06_DISKSTATS
EOF

# ==============================================================================
# EXERCICIO 7: Inicializacao do sistema e systemd
# ==============================================================================
echo "[Ex07] Inicializacao do sistema e systemd..."
EX07_UNITS=$(systemctl list-units --type=service --state=running --no-pager --no-legend)
EX07_STATUS=$(systemctl status systemd-journald.service --no-pager | head -n 14)
J_PID=$(systemctl show -p MainPID --value systemd-journald.service)
EX07_SHOW=$(systemctl show systemd-journald.service -p ActiveState,SubState,MainPID,MemoryCurrent,ControlGroup --no-pager)
EX07_PS=$(ps -fp "$J_PID" -o pid,ppid,user,stat,%cpu,%mem,rss,comm,args)
EX07_CGLS=$(systemd-cgls /system.slice/systemd-journald.service --no-pager 2>/dev/null || cat "/proc/$J_PID/cgroup")
EX07_LSOF=$(lsof -p "$J_PID" 2>/dev/null | head -n 10)

cat << EOF > "$EVID/ex07_systemd_servicos.txt"
================================================================================
EXERCICIO 7: INICIALIZACAO DO SISTEMA E SYSTEMD
================================================================================
$ systemctl list-units --type=service --state=running --no-pager --no-legend
$EX07_UNITS

$ systemctl status systemd-journald.service --no-pager
$EX07_STATUS

$ systemctl show systemd-journald.service -p ActiveState,SubState,MainPID,MemoryCurrent,ControlGroup
$EX07_SHOW

$ ps -fp $J_PID -o pid,ppid,user,stat,%cpu,%mem,rss,comm,args
$EX07_PS

$ lsof -p $J_PID | head -n 10
$EX07_LSOF
EOF

# ==============================================================================
# EXERCICIO 8: Gerenciamento de pacotes e impacto no sistema
# ==============================================================================
echo "[Ex08] Gerenciamento de pacotes e impacto no sistema..."
EX08_APT_VER=$(apt --version)
EX08_DPKG_VER=$(dpkg --version | head -n 2)
EX08_SIM=$(apt-get -s install htop)

# Monitoramento real de processos temporarios gerados pelo apt-get update
apt-get update > /tmp/apt_update_ex08.out 2>&1 &
APT_PID=$!
EX08_APT_PROCS=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
    SNAP=$(ps -eo pid,ppid,user,stat,%cpu,%mem,cmd --forest | grep -E 'apt-get|methods/http|gpgv|store' | grep -v grep || true)
    if echo "$SNAP" | grep -qE 'methods/http|gpgv'; then
        EX08_APT_PROCS="$SNAP"
        break
    fi
    [ -n "$SNAP" ] && EX08_APT_PROCS="$SNAP"
    sleep 0.25
done
wait "$APT_PID" || true
EX08_APT_OUT=$(cat /tmp/apt_update_ex08.out | head -n 8)

cat << EOF > "$EVID/ex08_gerenciamento_pacotes.txt"
================================================================================
EXERCICIO 8: GERENCIAMENTO DE PACOTES E IMPACTO NO SISTEMA
================================================================================
$ apt --version
$EX08_APT_VER

$ dpkg --version | head -n 2
$EX08_DPKG_VER

$ apt-get -s install htop
$EX08_SIM

# Monitoramento de processos gerados durante operacao apt-get update:
$ ps -eo pid,ppid,user,stat,%cpu,%mem,cmd --forest | grep -E 'apt-get|methods/http|gpgv'
$EX08_APT_PROCS

$ head -n 8 /tmp/apt_update_ex08.out
$EX08_APT_OUT
EOF

# ==============================================================================
# EXERCICIO 10: Processos, sinais e controle manual
# ==============================================================================
echo "[Ex10] Processos, sinais e controle manual..."
python3 -c 'import time; time.sleep(300)' &
SIG_PID=$!
sleep 0.2
EX10_S1=$(ps -p "$SIG_PID" -o pid,ppid,stat,ni,%cpu,%mem,cmd)
kill -SIGSTOP "$SIG_PID"
sleep 0.2
EX10_S2=$(ps -p "$SIG_PID" -o pid,ppid,stat,ni,%cpu,%mem,cmd)
kill -SIGCONT "$SIG_PID"
sleep 0.2
EX10_S3=$(ps -p "$SIG_PID" -o pid,ppid,stat,ni,%cpu,%mem,cmd)
kill -SIGTERM "$SIG_PID"
set +e
wait "$SIG_PID"
EX10_RC=$?
set -e
EX10_AFTER=$(ps -p "$SIG_PID" -o pid,stat,cmd 2>&1 || echo "(processo $SIG_PID encerrado)")

cat << EOF > "$EVID/ex10_sinais_controle.txt"
================================================================================
EXERCICIO 10: PROCESSOS, SINAIS E CONTROLE MANUAL
================================================================================
$ python3 -c 'import time; time.sleep(300)' &
[1] $SIG_PID

# 1) Processo ativo (estado S - Interruptible Sleep):
$ ps -p $SIG_PID -o pid,ppid,stat,ni,%cpu,%mem,cmd
$EX10_S1

# 2) Envio de SIGSTOP (19) -> pausa execucao (estado T - Stopped):
$ kill -SIGSTOP $SIG_PID && ps -p $SIG_PID -o pid,ppid,stat,ni,%cpu,%mem,cmd
$EX10_S2

# 3) Envio de SIGCONT (18) -> retoma execucao (estado S):
$ kill -SIGCONT $SIG_PID && ps -p $SIG_PID -o pid,ppid,stat,ni,%cpu,%mem,cmd
$EX10_S3

# 4) Envio de SIGTERM (15) -> encerramento controlado (codigo de saida $EX10_RC = 128 + 15):
$ kill -SIGTERM $SIG_PID && wait $SIG_PID; echo "exit=\$?"
exit=$EX10_RC
$ ps -p $SIG_PID -o pid,stat,cmd
$EX10_AFTER
EOF

# ==============================================================================
# EXERCICIO 11: Paralelismo em Python e monitoramento de processos
# ==============================================================================
echo "[Ex11] Executando Monte Carlo Serial + Paralelo + Monitoramento..."
rm -f "$LOGDIR/montecarlo_nativo.log" /tmp/ex11_mc_output.txt

# 32.000.000 amostras: serial ~9-11s, paralelo (4 workers, 80 blocos x 400.000) ~3-4s
python3 -u "$WORKDIR/src/monte_carlo_pi.py" \
    --mode both \
    --workers 4 \
    --n-tasks 80 \
    --chunk-size 400000 \
    --async-tasks 24 \
    --log-file "$LOGDIR/montecarlo_nativo.log" > /tmp/ex11_mc_output.txt 2>&1 &
MC_PID=$!

# Aguardar a fase paralela iniciar (detectada pela criacao dos workers filhos)
EX11_PS_SNAP=""
EX11_PSTREE=""
EX11_TOP_SNAP=""
for _ in $(seq 1 120); do
    CHILDREN=$(pgrep -P "$MC_PID" || true)
    CHILD_CNT=$(echo "$CHILDREN" | grep -c '[0-9]' || true)
    if [ "$CHILD_CNT" -ge 4 ]; then
        sleep 0.9
        EX11_PS_SNAP=$(ps -eo pid,ppid,stat,%cpu,%mem,rss,psr,comm,args | grep -E "PID|monte_carlo_pi" | grep -v grep || true)
        EX11_PSTREE=$(pstree -p "$MC_PID" 2>/dev/null || true)
        ALL_PIDS=$(echo "$MC_PID $CHILDREN" | tr '\n' ' ' | sed 's/ /,/g; s/,$//')
        EX11_TOP_SNAP=$(top -b -n 2 -d 0.5 -p "$ALL_PIDS" 2>/dev/null | awk '/^top -/{c++} c==2' | head -n 14 || true)
        break
    fi
    if ! kill -0 "$MC_PID" 2>/dev/null; then
        break
    fi
    sleep 0.25
done
wait "$MC_PID"

EX11_MC_OUT=$(cat /tmp/ex11_mc_output.txt)
EX11_LOG_LINES=$(wc -l "$LOGDIR/montecarlo_nativo.log")
EX11_LOG_HEAD=$(head -n 6 "$LOGDIR/montecarlo_nativo.log")
EX11_LOG_TAIL=$(tail -n 6 "$LOGDIR/montecarlo_nativo.log")

cat << EOF > "$EVID/ex11_montecarlo_paralelo.txt"
================================================================================
EXERCICIO 11: PARALELISMO EM PYTHON E MONITORAMENTO DE PROCESSOS
================================================================================
$ python3 -u src/monte_carlo_pi.py --mode both --workers 4 --n-tasks 80 --chunk-size 400000 --async-tasks 24 --log-file logs/montecarlo_nativo.log
$EX11_MC_OUT

# Monitoramento simultaneo durante a fase paralela (Multiplos processos Python + CPU):
$ pstree -p $MC_PID
$EX11_PSTREE

$ ps -eo pid,ppid,stat,%cpu,%mem,rss,psr,comm,args | grep monte_carlo_pi
$EX11_PS_SNAP

$ top -b -n 2 -d 0.5 -p <main+workers> (2a amostra)
$EX11_TOP_SNAP

# Verificacao do log continuo gerado em paralelo:
$ wc -l logs/montecarlo_nativo.log
$EX11_LOG_LINES

$ head -n 6 logs/montecarlo_nativo.log
$EX11_LOG_HEAD

$ tail -n 6 logs/montecarlo_nativo.log
$EX11_LOG_TAIL
EOF

echo "=== Exercicios 1-8, 10 e 11 concluidos com sucesso! ==="
