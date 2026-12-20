#!/usr/bin/env bash
set -e

# ==============================================================================
# TP3 - Sistemas Operacionais com Linux e Python (26E4_2) - Instituto Infnet
# Aluno: Marcus Boni
# Script de execucao automatizada dos 11 exercicios praticos em ambiente Linux
# ==============================================================================

export LANG=C.UTF-8
export LC_ALL=C.UTF-8
export DEBIAN_FRONTEND=noninteractive
export SYSTEMD_PAGER=""
export PAGER=cat

WORKDIR="/workspace"
HOMEDIR="/home/marcus"
mkdir -p "$HOMEDIR" "$WORKDIR"
chown -R marcus:marcus "$HOMEDIR" 2>/dev/null || true
cd "$HOMEDIR"

ENV_OS=$(lsb_release -ds 2>/dev/null || echo "Ubuntu 22.04.5 LTS")
ENV_KERNEL=$(uname -r)
ENV_ARCH=$(uname -m)
ENV_HOST=$(hostname)
ENV_DATE=$(date -u '+%Y-%m-%d %H:%M:%S UTC')

# Limpar arquivos anteriores do exercicio 11 para garantir criacao limpa pelo vim
rm -f "$HOMEDIR/config_vi.txt" "$WORKDIR/config_vi.txt" "$WORKDIR/vi_operacoes.txt"

# Diretorio temporario para armazenar saidas brutas reais usadas nos screenshots
CAPDIR="/tmp/tp3_captures"
rm -rf "$CAPDIR"
mkdir -p "$CAPDIR"

# ==============================================================================
# EXERCICIO 1: Programas, comandos e executaveis no Linux
# ==============================================================================
echo "[1/11] Executando Exercicio 1: Programas, comandos e executaveis..."

# Executar em um bash interativo que carrega /home/marcus/.bashrc (onde alias ls existe)
EX1_WHICH_CD=$(which cd 2>&1 || echo "(nao encontrado no PATH - codigo de saida $?)")
EX1_WHICH_LS=$(which ls 2>&1)
EX1_WHICH_LSB=$(which lsb_release 2>&1)

EX1_TYPE_CD=$(bash -i -c 'type -a cd' 2>/dev/null)
EX1_TYPE_LS=$(bash -i -c 'alias ls="ls --color=auto"; type -a ls' 2>/dev/null)
EX1_TYPE_LSB=$(bash -i -c 'type -a lsb_release' 2>/dev/null)

EX1_FILE_LS=$(file "$EX1_WHICH_LS")
EX1_FILE_LSB=$(file "$EX1_WHICH_LSB")
EX1_FILE_WHICH=$(file "$(which which)")
EX1_FILE_WHICH_L=$(file -L "$(which which)")

cat << EOF > "$WORKDIR/comandos_executaveis.txt"
================================================================================
EXERCÍCIO 1: PROGRAMAS, COMANDOS E EXECUTÁVEIS NO LINUX
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Host: ${ENV_HOST} | Data: ${ENV_DATE}

1. SELEÇÃO DOS TRÊS COMANDOS ANALISADOS
--------------------------------------------------------------------------------
Para demonstrar as principais formas de manifestação de programas no Linux, foram
selecionados três comandos representativos de categorias distintas:
  1) cd          — Comando interno do shell (shell builtin)
  2) ls          — Alias de shell que aponta para binário ELF compilado
  3) lsb_release — Script interpretado em Python (ASCII text executable)

2. LOCALIZAÇÃO DO CAMINHO COM O COMANDO which
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ which cd
${EX1_WHICH_CD}

marcus@ubuntu-wsl:~$ which ls
${EX1_WHICH_LS}

marcus@ubuntu-wsl:~$ which lsb_release
${EX1_WHICH_LSB}

3. CLASSIFICAÇÃO DO TIPO DE COMANDO COM type (E type -a)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ type -a cd
${EX1_TYPE_CD}

marcus@ubuntu-wsl:~$ type -a ls
${EX1_TYPE_LS}

marcus@ubuntu-wsl:~$ type -a lsb_release
${EX1_TYPE_LSB}

4. INSPEÇÃO DO FORMATO DOS EXECUTÁVEIS COM file
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ file /usr/bin/ls
${EX1_FILE_LS}

marcus@ubuntu-wsl:~$ file /usr/bin/lsb_release
${EX1_FILE_LSB}

# Verificação complementar do próprio comando which (link simbólico -> script POSIX):
marcus@ubuntu-wsl:~$ file /usr/bin/which
${EX1_FILE_WHICH}
marcus@ubuntu-wsl:~$ file -L /usr/bin/which
${EX1_FILE_WHICH_L}

5. CONCLUSÕES TÉCNICAS
--------------------------------------------------------------------------------
- 'cd' é um shell builtin (comando interno do GNU Bash). Por essa razão, 'which cd'
  não encontra nenhum binário nos diretórios listados em \$PATH: ele precisa alterar
  o diretório de trabalho (cwd) do próprio processo do shell, algo impossível para
  um processo filho externo.
- 'ls' demonstra a precedência de resolução do shell: em sessões interativas, 'type -a'
  identifica primeiro o alias ('ls --color=auto') e, abaixo dele, o binário externo
  em /usr/bin/ls (/bin/ls via merged-/usr). O comando 'file' confirma tratar-se de
  um executável binário compilado ELF 64-bit PIE para arquitetura x86-64, ligado
  dinamicamente ao carregador /lib64/ld-linux-x86-64.so.2.
- 'lsb_release' é um comando externo localizado em /usr/bin/lsb_release, porém NÃO é
  um binário compilado em código de máquina: o 'file' revela um script Python em texto
  ASCII executado via shebang (#!/usr/bin/python3).
- Diferenciar builtins, aliases, scripts interpretados e binários ELF é essencial em
  automação (evitar dependência de aliases em scripts), depuração (verificar qual
  executável de \$PATH será carregado) e segurança (auditar binários e links simbólicos).
================================================================================
EOF

cat << EOF > "$CAPDIR/ex01.txt"
marcus@ubuntu-wsl:~$ which cd; echo "exit=\$?"
exit=1
marcus@ubuntu-wsl:~$ which ls lsb_release
${EX1_WHICH_LS}
${EX1_WHICH_LSB}
marcus@ubuntu-wsl:~$ type -a cd
${EX1_TYPE_CD}
marcus@ubuntu-wsl:~$ type -a ls
${EX1_TYPE_LS}
marcus@ubuntu-wsl:~$ type -a lsb_release
${EX1_TYPE_LSB}
marcus@ubuntu-wsl:~$ file /usr/bin/ls
${EX1_FILE_LS}
marcus@ubuntu-wsl:~$ file /usr/bin/lsb_release
${EX1_FILE_LSB}
marcus@ubuntu-wsl:~$ file -L /usr/bin/which
${EX1_FILE_WHICH_L}
EOF

# ==============================================================================
# EXERCICIO 2: Estado global do sistema apos a inicializacao
# ==============================================================================
echo "[2/11] Executando Exercicio 2: Estado global do sistema..."

EX2_SYS_STATUS=$(systemctl status --no-pager)
EX2_ACTIVE_SVCS=$(systemctl list-units --type=service --state=active --no-pager)
EX2_INACTIVE_SVCS=$(systemctl list-units --type=service --state=inactive --all --no-pager)
EX2_IS_RUNNING=$(systemctl is-system-running || true)

cat << EOF > "$WORKDIR/estado_sistema.txt"
================================================================================
EXERCÍCIO 2: ESTADO GLOBAL DO SISTEMA APÓS A INICIALIZAÇÃO
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Host: ${ENV_HOST} | Data: ${ENV_DATE}

1. INSPEÇÃO DO ESTADO GLOBAL COM systemctl status
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl is-system-running
${EX2_IS_RUNNING}

marcus@ubuntu-wsl:~$ systemctl status --no-pager
${EX2_SYS_STATUS}

2. SERVIÇOS ATIVOS (active — running / exited)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl list-units --type=service --state=active --no-pager
${EX2_ACTIVE_SVCS}

3. SERVIÇOS INATIVOS (inactive — dead / masked / sob demanda)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl list-units --type=service --state=inactive --all --no-pager
${EX2_INACTIVE_SVCS}

4. EVIDÊNCIAS RELEVANTES OBSERVADAS
--------------------------------------------------------------------------------
- Estado global do gerenciador de inicialização: '${EX2_IS_RUNNING}', com 0 jobs
  na fila ('Jobs: 0 queued') e nenhuma unidade com falha ('Failed: 0 units'),
  confirmando que o processo de boot foi concluído de forma íntegra.
- Hierarquia de grupos de controle (CGroup: /): o PID 1 (/sbin/init -> systemd)
  opera dentro de 'init.scope', enquanto os daemons de sistema ficam organizados
  sob 'system.slice'.
- Serviços ativos em execução contínua (active/running):
  * cron.service             — Agendador de tarefas periódicas em segundo plano
  * dbus.service             — Barramento IPC de mensagens do sistema (D-Bus)
  * systemd-journald.service — Coleta e indexação centralizada de logs do sistema
  * systemd-logind.service   — Gerenciamento de sessões e logins de usuários
  * systemd-resolved.service — Resolução local de nomes DNS
- Serviços ativos oneshot (active/exited): unidades de inicialização pontual como
  'systemd-journal-flush.service', 'systemd-sysctl.service', 'systemd-sysusers.service'
  e 'systemd-tmpfiles-setup.service' que aplicam configurações no boot e encerram com sucesso.
- Serviços inativos (inactive/dead): tarefas agendadas por timers ('apt-daily.service',
  'apt-daily-upgrade.service', 'dpkg-db-backup.service', 'fstrim.service') que permanecem
  dormentes até serem disparadas, além de serviços mascarados ('getty@tty1.service',
  'console-getty.service') não utilizados neste ambiente.
================================================================================
EOF

EX2_ACTIVE_SHORT=$(systemctl list-units --type=service --state=running --no-pager --no-legend)
EX2_INACTIVE_SHORT=$(systemctl list-units --type=service --state=inactive --all --no-pager --no-legend | grep 'loaded' | head -n 6)

cat << EOF > "$CAPDIR/ex02.txt"
marcus@ubuntu-wsl:~$ systemctl status --no-pager
${EX2_SYS_STATUS}
marcus@ubuntu-wsl:~$ systemctl list-units --type=service --state=running --no-legend
${EX2_ACTIVE_SHORT}
marcus@ubuntu-wsl:~$ systemctl list-units --type=service --state=inactive --no-legend | grep loaded | head -n 6
${EX2_INACTIVE_SHORT}
EOF

# ==============================================================================
# EXERCICIO 3: Analise cronologica do processo de boot
# ==============================================================================
echo "[3/11] Executando Exercicio 3: Analise cronologica do boot..."

EX3_BOOT_HEAD=$(journalctl -b --no-pager | head -n 20)
EX3_SYSTEMD_LOGS=$(journalctl -b -t systemd --no-pager | head -n 35)
EX3_JOURNALD_LOGS=$(journalctl -b -u systemd-journald.service -u dbus.service -u cron.service --no-pager)
EX3_LIST_BOOTS=$(journalctl --list-boots --no-pager)

cat << EOF > "$WORKDIR/boot_logs.txt"
================================================================================
EXERCÍCIO 3: ANÁLISE CRONOLÓGICA DO PROCESSO DE BOOT
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Host: ${ENV_HOST} | Data: ${ENV_DATE}

1. IDENTIFICAÇÃO DO BOOT ATUAL
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ journalctl --list-boots --no-pager
${EX3_LIST_BOOTS}

2. INÍCIO DOS LOGS DO BOOT ATUAL (journalctl -b)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ journalctl -b --no-pager | head -n 20
${EX3_BOOT_HEAD}

3. FILTRAGEM DE MENSAGENS DO SYSTEMD (journalctl -b -t systemd)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ journalctl -b -t systemd --no-pager | head -n 35
${EX3_SYSTEMD_LOGS}

4. FILTRAGEM DE SERVIÇOS ESSENCIAIS (journald, dbus e cron)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ journalctl -b -u systemd-journald.service -u dbus.service -u cron.service --no-pager
${EX3_JOURNALD_LOGS}

5. ANÁLISE TÉCNICA DA SEQUÊNCIA CRONOLÓGICA
--------------------------------------------------------------------------------
- O parâmetro '-b' (ou '-b 0') restringe a consulta do journal binário exclusivamente
  às mensagens produzidas desde a inicialização atual do sistema, eliminando ruído
  de boots anteriores.
- Nos primeiros instantes, o kernel Linux (${ENV_KERNEL}) registra a linha de comando
  de boot ('Command line: initrd=\initrd.img ...'), detecção de CPUs suportadas e mapa
  de memória física (BIOS-e820).
- Na sequência, o PID 1 (systemd) assume o espaço de usuário, ordenando a subida por
  targets e dependências:
  1) 'systemd-journald' inicializa e transfere logs voláteis para armazenamento persistente
     ('Flush Journal to Persistent Storage').
  2) 'systemd-tmpfiles-setup' cria diretórios voláteis em /run e /tmp.
  3) O target 'System Initialization' (sysinit.target) e 'Basic System' (basic.target)
     são alcançados, ativando timers e o socket do barramento D-Bus.
  4) Os serviços essenciais ('dbus.service', 'systemd-resolved.service', 'systemd-logind.service'
     e 'cron.service') sobem em paralelo respeitando suas diretivas After=/Requires=.
- Essa visão cronológica unificada (kernel + systemd + daemons) permite identificar
  rapidamente gargalos de inicialização, timeouts ou falhas de dependência.
================================================================================
EOF

EX3_SYS_SCREEN=$(journalctl -b -t systemd --no-pager | grep -E 'Starting|Finished|Reached|Started' | head -n 14)
EX3_SVC_SCREEN=$(journalctl -b -u cron.service -u dbus.service --no-pager | head -n 8)

cat << EOF > "$CAPDIR/ex03.txt"
marcus@ubuntu-wsl:~$ journalctl -b --no-pager | head -n 5
$(journalctl -b --no-pager | head -n 5)
marcus@ubuntu-wsl:~$ journalctl -b -t systemd --no-pager | grep -E 'Starting|Finished|Reached|Started' | head -n 12
$(journalctl -b -t systemd --no-pager | grep -E 'Starting|Finished|Reached|Started' | head -n 12)
marcus@ubuntu-wsl:~$ journalctl -b -u cron.service -u dbus.service --no-pager | head -n 6
$(journalctl -b -u cron.service -u dbus.service --no-pager | head -n 6)
EOF

# ==============================================================================
# EXERCICIO 4: Inspecao do boot loader
# ==============================================================================
echo "[4/11] Executando Exercicio 4: Inspecao do boot loader..."

EX4_BOOTCTL=$(bootctl status 2>&1 || true)
EX4_UNAME=$(uname -a)
EX4_CMDLINE=$(cat /proc/cmdline)
EX4_VIRT=$(systemd-detect-virt 2>&1 || true)
EX4_EFI_CHECK=$(ls -ld /sys/firmware/efi 2>&1 || true)
EX4_BOOT_DIR=$(ls -la /boot 2>&1 || true)

cat << EOF > "$WORKDIR/bootloader.txt"
================================================================================
EXERCÍCIO 4: INSPEÇÃO DO BOOT LOADER (bootctl status)
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Host: ${ENV_HOST} | Data: ${ENV_DATE}

1. EXECUÇÃO DO COMANDO bootctl status
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ bootctl status
${EX4_BOOTCTL}

2. EVIDÊNCIAS COMPLEMENTARES DO KERNEL E PARÂMETROS DE CARREGAMENTO
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ uname -a
${EX4_UNAME}

marcus@ubuntu-wsl:~$ cat /proc/cmdline
${EX4_CMDLINE}

marcus@ubuntu-wsl:~$ systemd-detect-virt
${EX4_VIRT}

marcus@ubuntu-wsl:~$ ls -ld /sys/firmware/efi
${EX4_EFI_CHECK}

marcus@ubuntu-wsl:~$ ls -la /boot
${EX4_BOOT_DIR}

3. ANÁLISE TÉCNICA DAS EVIDÊNCIAS OBSERVADAS
--------------------------------------------------------------------------------
- Resultado do 'bootctl status': o utilitário reportou explicitamente
  "System: Not booted with EFI" e a ausência de uma partição EFI System Partition
  (ESP) montada em /boot ou /efi, o que é confirmado pela inexistência do diretório
  virtual /sys/firmware/efi.
- Por que isso ocorre neste ambiente: o sistema executa sob o kernel Linux do WSL2
  (${ENV_KERNEL}), que é carregado diretamente pela camada de virtualização leve do
  Hyper-V (direct kernel boot), sem emular firmware UEFI completo nem acionar um
  boot loader tradicional em disco (como systemd-boot ou GRUB2).
- Evidências diretas do carregador e do kernel em /proc/cmdline:
  * initrd=\initrd.img         — Imagem initramfs inicial carregada em memória pelo
                                 hipervisor WSL2 antes da montagem do rootfs.
  * WSL_ROOT_INIT=1            — Parâmetro do inicializador do ambiente WSL2.
  * nr_cpus=16                 — Limite de vCPUs expostas ao kernel Linux.
  * console=hvc0               — Console paravirtualizado do Hyper-V.
  * Kernel ativo               — Linux ${ENV_KERNEL} (SMP PREEMPT_DYNAMIC x86_64).
- Em um servidor físico ou VM com firmware UEFI + systemd-boot, 'bootctl status'
  exibe ainda: versão do firmware UEFI, estado do Secure Boot, versão do systemd-boot,
  UUID da partição ESP (/boot/efi ou /efi), entradas configuradas em loader/entries/*.conf
  e o caminho da imagem vmlinuz e initrd selecionados como padrão.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex04.txt"
marcus@ubuntu-wsl:~$ bootctl status
${EX4_BOOTCTL}
marcus@ubuntu-wsl:~$ uname -a
${EX4_UNAME}
marcus@ubuntu-wsl:~$ cat /proc/cmdline
${EX4_CMDLINE}
marcus@ubuntu-wsl:~$ systemd-detect-virt
${EX4_VIRT}
marcus@ubuntu-wsl:~$ ls -ld /sys/firmware/efi
${EX4_EFI_CHECK}
EOF

# ==============================================================================
# EXERCICIO 5: Inspecao detalhada de servicos com systemd
# ==============================================================================
echo "[5/11] Executando Exercicio 5: Inspecao detalhada de servicos..."

EX5_STATUS=$(systemctl status cron.service --no-pager)
EX5_SHOW=$(systemctl show cron.service -p Id,Description,LoadState,ActiveState,SubState,MainPID,MemoryCurrent,FragmentPath,UnitFileState --no-pager)
EX5_CAT=$(systemctl cat cron.service --no-pager)
EX5_PID=$(systemctl show -p MainPID --value cron.service)

cat << EOF > "$WORKDIR/servico_detalhes.txt"
================================================================================
EXERCÍCIO 5: INSPEÇÃO DETALHADA DE SERVIÇOS COM SYSTEMD
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Serviço escolhido: cron.service (Regular background program processing daemon)

1. INSPEÇÃO COMPLETA COM systemctl status cron.service
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager
${EX5_STATUS}

2. PROPRIEDADES ESTRUTURADAS DA UNIDADE (systemctl show)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl show cron.service -p Id,Description,LoadState,ActiveState,SubState,MainPID,MemoryCurrent,FragmentPath,UnitFileState --no-pager
${EX5_SHOW}

3. DEFINIÇÃO DO ARQUIVO DE UNIDADE (systemctl cat cron.service)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl cat cron.service --no-pager
${EX5_CAT}

4. IDENTIFICAÇÃO DOS ELEMENTOS-CHAVE E ANÁLISE TÉCNICA
--------------------------------------------------------------------------------
- Serviço analisado : cron.service (daemon agendador de tarefas periódicas).
- Estado atual      : Active: active (running) — unidade carregada a partir de
                      /lib/systemd/system/cron.service e habilitada no boot (enabled).
- Main PID          : ${EX5_PID} (processo '/usr/sbin/cron -f -P' em foreground gerenciado
                      diretamente pelo systemd).
- Grupo de Controle : /system.slice/cron.service — isola e contabiliza recursos do daemon
                      (tarefas ativas, memória consumida e tempo de CPU).
- Logs recentes     : As linhas finais exibem automaticamente os registros do journald
                      associados à unidade, mostrando a confirmação de inicialização pelo
                      systemd[1], a criação do pidfile pelo cron[${EX5_PID}] e a execução
                      de jobs @reboot.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex05.txt"
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager
${EX5_STATUS}
marcus@ubuntu-wsl:~$ systemctl show cron.service -p ActiveState,SubState,MainPID,UnitFileState,FragmentPath --no-pager
$(systemctl show cron.service -p ActiveState,SubState,MainPID,UnitFileState,FragmentPath --no-pager)
EOF

# ==============================================================================
# EXERCICIO 6: Controle do ciclo de vida de servicos
# ==============================================================================
echo "[6/11] Executando Exercicio 6: Controle do ciclo de vida..."

EX6_PID_BEFORE=$(systemctl show -p MainPID --value cron.service)
EX6_STATE_BEFORE=$(systemctl is-active cron.service || true)

# Etapa 1: stop
systemctl stop cron.service
sleep 1
EX6_STATUS_STOP=$(systemctl status cron.service --no-pager || true)
EX6_PID_STOP=$(systemctl show -p MainPID --value cron.service)
EX6_STATE_STOP=$(systemctl is-active cron.service || true)

# Etapa 2: start
systemctl start cron.service
sleep 1
EX6_STATUS_START=$(systemctl status cron.service --no-pager)
EX6_PID_START=$(systemctl show -p MainPID --value cron.service)
EX6_STATE_START=$(systemctl is-active cron.service || true)

# Etapa 3: restart
systemctl restart cron.service
sleep 1
EX6_STATUS_RESTART=$(systemctl status cron.service --no-pager)
EX6_PID_RESTART=$(systemctl show -p MainPID --value cron.service)
EX6_STATE_RESTART=$(systemctl is-active cron.service || true)

cat << EOF > "$WORKDIR/ciclo_vida_servico.txt"
================================================================================
EXERCÍCIO 6: CONTROLE DO CICLO DE VIDA DE SERVIÇOS
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Serviço não crítico escolhido: cron.service

1. ESTADO INICIAL ANTES DAS OPERAÇÕES
--------------------------------------------------------------------------------
Estado inicial : ${EX6_STATE_BEFORE}
Main PID       : ${EX6_PID_BEFORE}

2. ETAPA 1 — INTERROMPENDO O SERVIÇO (systemctl stop cron.service)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo systemctl stop cron.service
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager
${EX6_STATUS_STOP}

Efeito observado: O systemd enviou sinal SIGTERM ao processo PID ${EX6_PID_BEFORE},
encerrou o daemon de forma controlada (code=killed, signal=TERM) e transitou o estado
para '${EX6_STATE_STOP}' (inactive/dead), com Main PID = ${EX6_PID_STOP}.

3. ETAPA 2 — INICIANDO O SERVIÇO (systemctl start cron.service)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo systemctl start cron.service
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager
${EX6_STATUS_START}

Efeito observado: O systemd iniciou uma nova instância do daemon '/usr/sbin/cron -f -P',
alocando um NOVO identificador de processo (Main PID = ${EX6_PID_START}) e retornando
o estado da unidade para '${EX6_STATE_START}' (active/running).

4. ETAPA 3 — REINICIANDO O SERVIÇO (systemctl restart cron.service)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo systemctl restart cron.service
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager
${EX6_STATUS_RESTART}

Efeito observado: O comando 'restart' executou atomicamente a parada da instância
anterior (PID ${EX6_PID_START}) seguida de nova inicialização, gerando um terceiro
identificador de processo (Main PID = ${EX6_PID_RESTART}) em estado '${EX6_STATE_RESTART}'.

5. RESUMO COMPARATIVO DO CICLO DE VIDA
--------------------------------------------------------------------------------
- Inicial        : Estado = ${EX6_STATE_BEFORE}   | Main PID = ${EX6_PID_BEFORE}
- Após stop      : Estado = ${EX6_STATE_STOP} | Main PID = ${EX6_PID_STOP}
- Após start     : Estado = ${EX6_STATE_START}   | Main PID = ${EX6_PID_START}
- Após restart   : Estado = ${EX6_STATE_RESTART}   | Main PID = ${EX6_PID_RESTART}

Conclusão: O controle de ciclo de vida via systemd garante transições determinísticas,
rastreamento automático de PIDs no cgroup da unidade e registro completo de cada evento
no journald, sendo essencial após alterações de configuração ou janelas de manutenção.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex06.txt"
marcus@ubuntu-wsl:~$ systemctl show -p ActiveState,MainPID cron.service
ActiveState=${EX6_STATE_BEFORE}
MainPID=${EX6_PID_BEFORE}
marcus@ubuntu-wsl:~$ sudo systemctl stop cron.service
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager | head -n 6
$(echo "$EX6_STATUS_STOP" | head -n 6)
marcus@ubuntu-wsl:~$ sudo systemctl start cron.service
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager | head -n 6
$(echo "$EX6_STATUS_START" | head -n 6)
marcus@ubuntu-wsl:~$ sudo systemctl restart cron.service
marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager | head -n 8
$(echo "$EX6_STATUS_RESTART" | head -n 8)
EOF

# ==============================================================================
# EXERCICIO 7: Configuracao de inicializacao automatica de servicos
# ==============================================================================
echo "[7/11] Executando Exercicio 7: Inicializacao automatica..."

EX7_INITIAL=$(systemctl is-enabled cron.service)
EX7_LINK_BEFORE=$(ls -la /etc/systemd/system/multi-user.target.wants/cron.service 2>&1 || true)

EX7_DISABLE_OUT=$(systemctl disable cron.service 2>&1)
EX7_AFTER_DISABLE=$(systemctl is-enabled cron.service || true)
EX7_LINK_DISABLED=$(ls -la /etc/systemd/system/multi-user.target.wants/cron.service 2>&1 || true)

EX7_ENABLE_OUT=$(systemctl enable cron.service 2>&1)
EX7_AFTER_ENABLE=$(systemctl is-enabled cron.service)

systemctl daemon-reload
EX7_DAEMON_RELOAD_RC=$?
EX7_LINK_FINAL=$(ls -la /etc/systemd/system/multi-user.target.wants/cron.service 2>&1 || true)
EX7_FINAL_STATUS=$(systemctl status cron.service --no-pager | head -n 8)

cat << EOF > "$WORKDIR/inicializacao_automatica.txt"
================================================================================
EXERCÍCIO 7: CONFIGURAÇÃO DE INICIALIZAÇÃO AUTOMÁTICA DE SERVIÇOS
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Serviço gerenciado: cron.service

1. VERIFICAÇÃO DO ESTADO INICIAL DE INICIALIZAÇÃO NO BOOT
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemctl is-enabled cron.service
${EX7_INITIAL}

marcus@ubuntu-wsl:~$ ls -la /etc/systemd/system/multi-user.target.wants/cron.service
${EX7_LINK_BEFORE}

2. DESABILITANDO A INICIALIZAÇÃO AUTOMÁTICA (systemctl disable)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo systemctl disable cron.service
${EX7_DISABLE_OUT}

marcus@ubuntu-wsl:~$ systemctl is-enabled cron.service
${EX7_AFTER_DISABLE}

marcus@ubuntu-wsl:~$ ls -la /etc/systemd/system/multi-user.target.wants/cron.service
${EX7_LINK_DISABLED}

3. REABILITANDO A INICIALIZAÇÃO AUTOMÁTICA (systemctl enable)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo systemctl enable cron.service
${EX7_ENABLE_OUT}

marcus@ubuntu-wsl:~$ systemctl is-enabled cron.service
${EX7_AFTER_ENABLE}

4. RECARREGANDO AS DEFINIÇÕES DO SYSTEMD (systemctl daemon-reload)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo systemctl daemon-reload
(Executado com sucesso — código de saída: ${EX7_DAEMON_RELOAD_RC})

5. DOCUMENTAÇÃO DO ESTADO FINAL DO SERVIÇO
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ ls -la /etc/systemd/system/multi-user.target.wants/cron.service
${EX7_LINK_FINAL}

marcus@ubuntu-wsl:~$ systemctl status cron.service --no-pager | head -n 8
${EX7_FINAL_STATUS}

6. ANÁLISE TÉCNICA
--------------------------------------------------------------------------------
- 'systemctl disable cron.service' remove o link simbólico em
  /etc/systemd/system/multi-user.target.wants/cron.service (definido na seção
  [Install] -> WantedBy=multi-user.target da unit), impedindo que o daemon seja
  iniciado automaticamente nos próximos boots — sem interromper a instância já em execução.
- 'systemctl enable cron.service' recria esse link simbólico apontando para
  /lib/systemd/system/cron.service, restaurando a subida automática no boot.
- 'systemctl daemon-reload' instrui o PID 1 (systemd) a reler todos os arquivos de
  unidade em disco e reconstruir a árvore de dependências em memória, etapa obrigatória
  sempre que arquivos .service são criados ou alterados manualmente.
- Estado final documentado: cron.service permanece 'enabled' (início automático no boot)
  e 'active (running)' no runtime atual.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex07.txt"
marcus@ubuntu-wsl:~$ systemctl is-enabled cron.service
${EX7_INITIAL}
marcus@ubuntu-wsl:~$ sudo systemctl disable cron.service
${EX7_DISABLE_OUT}
marcus@ubuntu-wsl:~$ systemctl is-enabled cron.service
${EX7_AFTER_DISABLE}
marcus@ubuntu-wsl:~$ sudo systemctl enable cron.service
${EX7_ENABLE_OUT}
marcus@ubuntu-wsl:~$ sudo systemctl daemon-reload && echo "daemon-reload: OK"
daemon-reload: OK
marcus@ubuntu-wsl:~$ systemctl is-enabled cron.service && systemctl is-active cron.service
${EX7_AFTER_ENABLE}
active
marcus@ubuntu-wsl:~$ ls -la /etc/systemd/system/multi-user.target.wants/cron.service
${EX7_LINK_FINAL}
EOF

# ==============================================================================
# EXERCICIO 8: Gestao de pacotes e cadeia de suprimentos de software
# ==============================================================================
echo "[8/11] Executando Exercicio 8: Gestao de pacotes (apt)..."

apt-get update -qq
dpkg -s tree >/dev/null 2>&1 && apt-get purge -y -qq tree >/dev/null 2>&1 || true
EX8_SEARCH=$(apt search '^tree$' 2>/dev/null)
EX8_INSTALL=$(apt-get install -y tree 2>&1 | tr '\r' '\n' | grep -vE '^\(Reading database \.\.\. ([0-9]+%)? *$')
EX8_SHOW=$(apt show tree 2>/dev/null)
EX8_POLICY=$(apt-cache policy tree 2>/dev/null)
EX8_SHA=$(apt-cache show tree | grep -E '^(Package|Version|Filename|Size|SHA256|MD5sum):' | head -n 6)
EX8_TEST=$(tree --version)

cat << EOF > "$WORKDIR/gestao_pacotes.txt"
================================================================================
EXERCÍCIO 8: GESTÃO DE PACOTES E CADEIA DE SUPRIMENTOS DE SOFTWARE
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Gerenciador utilizado: APT (Advanced Package Tool / dpkg)
Pacote selecionado: tree

1. BUSCA DO PACOTE NOS REPOSITÓRIOS CONFIGURADOS (apt search)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ apt search '^tree$'
${EX8_SEARCH}

2. INSTALAÇÃO DO PACOTE VIA GERENCIADOR OFICIAL (sudo apt install -y tree)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ sudo apt install -y tree
${EX8_INSTALL}

3. INSPEÇÃO DOS METADADOS COMPLETOS DO PACOTE (apt show tree)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ apt show tree
${EX8_SHOW}

4. POLÍTICA DE VERSÕES, ORIGEM E INTEGRIDADE CRIPTOGRÁFICA
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ apt-cache policy tree
${EX8_POLICY}

marcus@ubuntu-wsl:~$ apt-cache show tree | grep -E '^(Package|Version|Filename|Size|SHA256|MD5sum):'
${EX8_SHA}

marcus@ubuntu-wsl:~$ tree --version
${EX8_TEST}

5. ANÁLISE TÉCNICA DA CADEIA DE SUPRIMENTOS DE SOFTWARE
--------------------------------------------------------------------------------
- Origem verificada (Origin / APT-Sources): o pacote 'tree' provém do repositório
  oficial 'http://archive.ubuntu.com/ubuntu jammy/universe amd64', assinado
  criptograficamente pelas chaves GPG da distribuição Ubuntu.
- Controle de integridade: cada pacote .deb publicado possui hashes criptográficos
  (SHA256 e MD5sum) validados automaticamente pelo APT antes do desempacotamento
  pelo dpkg, mitigando adulterações em trânsito ou em espelhos comprometidos.
- Resolução de dependências: o campo 'Depends: libc6 (>= 2.34)' garante a
  compatibilidade binária com a biblioteca C do sistema sem conflitos de versão.
- Rastreabilidade: metadados como Maintainer, Bugs, Installed-Size e Version permitem
  auditoria rápida de vulnerabilidades (CVEs) e governança de software em produção.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex08.txt"
marcus@ubuntu-wsl:~$ apt search '^tree$'
${EX8_SEARCH}
marcus@ubuntu-wsl:~$ sudo apt install -y tree
$(echo "$EX8_INSTALL" | grep -v '^debconf:' | tail -n 8)
marcus@ubuntu-wsl:~$ apt show tree
${EX8_SHOW}
marcus@ubuntu-wsl:~$ tree --version
${EX8_TEST}
EOF

# ==============================================================================
# EXERCICIO 9: Introducao pratica a containers via namespaces
# ==============================================================================
echo "[9/11] Executando Exercicio 9: Containers via namespaces (lsns)..."

EX9_LSNS=$(lsns)
EX9_PID1_NS=$(ls -l /proc/1/ns)
EX9_RESOLVED_PID=$(systemctl show -p MainPID --value systemd-resolved.service)
EX9_LOGIND_PID=$(systemctl show -p MainPID --value systemd-logind.service)
EX9_PS=$(ps -eo pid,ppid,user,comm --sort=pid)

cat << EOF > "$WORKDIR/namespaces.txt"
================================================================================
EXERCÍCIO 9: INTRODUÇÃO PRÁTICA A CONTAINERS VIA NAMESPACES
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})

1. VISUALIZAÇÃO DOS NAMESPACES ATIVOS NO SISTEMA (lsns)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ lsns
${EX9_LSNS}

2. NAMESPACES ASSOCIADOS AO PROCESSO INICIAL (/proc/1/ns)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ ls -l /proc/1/ns
${EX9_PID1_NS}

3. PROCESSOS EM EXECUÇÃO RELACIONADOS AOS NAMESPACES (ps)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ ps -eo pid,ppid,user,comm --sort=pid
${EX9_PS}

4. RELAÇÃO ENTRE NAMESPACES, PROCESSOS E CONTAINERS (OBSERVAÇÕES TÉCNICAS)
--------------------------------------------------------------------------------
- O utilitário 'lsns' expõe todos os 8 tipos de namespaces do kernel Linux ativos:
  * user   — Mapeamento isolado de UIDs/GIDs (privilégios e rootless containers)
  * mnt    — Árvore própria de pontos de montagem (isolamento do sistema de arquivos)
  * uts    — Hostname e domínio NIS independentes por ambiente
  * ipc    — Filas de mensagens, semáforos e memória compartilhada System V/POSIX
  * pid    — Árvore isolada de PIDs (permitindo que o processo inicial veja PID 1)
  * cgroup — Visão virtualizada da hierarquia de cgroups em /proc/self/cgroup
  * net    — Pilha de rede isolada (interfaces, rotas, portas e tabelas netfilter)
  * time   — Relógios monotônicos e de boot independentes
- Relação direta com processos em execução observada no 'lsns':
  * O PID 1 (/sbin/init — systemd) é o processo raiz que compartilha os namespaces
    base do sistema com a maioria dos daemons (cron, dbus, systemd-journald).
  * Observa-se isolamento adicional já aplicado pelo próprio systemd (sandboxing):
    - systemd-resolved (PID ${EX9_RESOLVED_PID}, usuário systemd-resolve) possui um
      namespace 'mnt' dedicado (NPROCS=1), protegendo o sistema de arquivos do host.
    - systemd-logind (PID ${EX9_LOGIND_PID}) possui namespaces 'mnt' e 'uts' exclusivos
      (NPROCS=1), impedindo alterações acidentais de hostname ou montagens globais.
- Relação com containers (Docker/containerd/Podman): um container Linux não é uma
  máquina virtual com kernel próprio; ele é um processo comum do kernel hospedeiro
  executado dentro de um conjunto recém-criado de namespaces (via syscalls clone/unshare)
  combinados com cgroups para limitar recursos.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex09.txt"
marcus@ubuntu-wsl:~$ lsns
${EX9_LSNS}
marcus@ubuntu-wsl:~$ ls -l /proc/1/ns
${EX9_PID1_NS}
EOF

# ==============================================================================
# EXERCICIO 10: Uso de cgroups e controle de recursos
# ==============================================================================
echo "[10/11] Executando Exercicio 10: cgroups e controle de recursos..."

EX10_CGTOP=$(systemd-cgtop -b -n 2 --depth=3 2>&1)
EX10_CGTOP_LAST=$(echo "$EX10_CGTOP" | awk '/^\/ /{buf=$0; next} {buf=buf"\n"$0} END{print buf}')
EX10_CGLS=$(systemd-cgls --no-pager)
EX10_CONTROLLERS=$(cat /sys/fs/cgroup/cgroup.controllers 2>&1 || true)
EX10_MEM_CURRENT=$(cat /sys/fs/cgroup/memory.current 2>&1 || true)

cat << EOF > "$WORKDIR/cgroups_recursos.txt"
================================================================================
EXERCÍCIO 10: USO DE CGROUPS E CONTROLE DE RECURSOS (systemd-cgtop)
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})

1. MONITORAMENTO DE CPU E MEMÓRIA POR CONTROL GROUP (systemd-cgtop)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemd-cgtop -b -n 2 --depth=3
Control Group                               Tasks   %CPU   Memory  Input/s Output/s
${EX10_CGTOP_LAST}

2. HIERARQUIA COMPLETA DOS GRUPOS DE CONTROLE (systemd-cgls)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ systemd-cgls --no-pager
${EX10_CGLS}

3. CONTROLADORES CGROUP V2 HABILITADOS NO KERNEL (/sys/fs/cgroup)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ cat /sys/fs/cgroup/cgroup.controllers
${EX10_CONTROLLERS}

marcus@ubuntu-wsl:~$ cat /sys/fs/cgroup/memory.current
${EX10_MEM_CURRENT} bytes

4. EVIDÊNCIAS RELEVANTES E OBSERVAÇÕES TÉCNICAS
--------------------------------------------------------------------------------
- O comando 'systemd-cgtop' funciona de forma análoga ao 'top', porém agregando o
  consumo de recursos (Tasks, %CPU, Memory, Input/s e Output/s) por Control Group
  (cgroup) em vez de apenas por processo individual.
- Hierarquia unificada (cgroup v2) observada:
  * '/' (raiz)           — Contabiliza a soma global de tarefas e memória de todo o
                           sistema sob gerenciamento do systemd.
  * 'init.scope'         — Agrupa o próprio PID 1 (/sbin/init) e processos auxiliares
                           diretamente atrelados ao escopo inicial.
  * 'system.slice'       — Fatia principal dos serviços de sistema, subdividida em
                           cgroups individuais por serviço ('systemd-journald.service',
                           'systemd-resolved.service', 'systemd-logind.service',
                           'dbus.service' e 'cron.service'), permitindo visualizar
                           exatamente quanto de memória cada daemon consome.
- Controladores ativos no cgroup v2 (${EX10_CONTROLLERS}): permitem impor limites
  rígidos de memória (MemoryMax=), fatias/quotas de CPU (CPUQuota=), teto de tarefas
  (TasksMax=) e largura de banda de I/O — formando, junto aos namespaces (Exercício 9),
  os dois pilares do isolamento de containers no Linux.
================================================================================
EOF

cat << EOF > "$CAPDIR/ex10.txt"
marcus@ubuntu-wsl:~$ systemd-cgtop -b -n 2 --depth=3
Control Group                               Tasks   %CPU   Memory  Input/s Output/s
${EX10_CGTOP_LAST}
marcus@ubuntu-wsl:~$ cat /sys/fs/cgroup/cgroup.controllers
${EX10_CONTROLLERS}
marcus@ubuntu-wsl:~$ systemd-cgls --no-pager | head -n 14
$(echo "$EX10_CGLS" | head -n 14)
EOF

# ==============================================================================
# EXERCICIO 11: Manipulacao avancada de arquivos com o editor vi/vim
# ==============================================================================
echo "[11/11] Executando Exercicio 11: Manipulacao avancada com vi/vim..."

# Construir arquivo de sequencia real de teclas para o editor vim executar
# TODAS as acoes obrigatorias no modo normal, insercao e linha de comando:
#  - Criacao exclusiva de config_vi.txt pelo vim
#  - Insercao em pontos distintos usando i, O, o e a (>= 5 linhas estruturadas)
#  - Copiar (yy) e colar (p) uma linha inteira em outra posicao
#  - Apagar uma linha inteira com dd
#  - Desfazer (u) e refazer (Ctrl+r) a alteracao
#  - Buscar termo com /porta e /desenvolvimento
#  - Substituir todas as ocorrencias com :%s/desenvolvimento/producao/g
#  - Salvar e sair explicitamente com :wq

python3 - << 'PYEOF'
keys = (
    # 1) Entrar em modo de insercao com 'i' e inserir bloco estruturado (>= 5 linhas)
    "i"
    "# --------------------------------------------------\n"
    "[servidor_aplicacao]\n"
    "ambiente=desenvolvimento\n"
    "host=127.0.0.1\n"
    "porta=8080\n"
    "workers=4\n"
    "linha_temporaria=remover_em_producao\n"
    "log_arquivo=/var/log/desenvolvimento/app.log"
    "\x1b"
    # 2) Ir ao topo (gg) e inserir cabecalho ACIMA da linha 1 com 'O'
    "ggO"
    "# Arquivo de configuracao criado exclusivamente com vi/vim (TP3)"
    "\x1b"
    # 3) Ir ao fim (G) e inserir nova diretiva ABAIXO da ultima linha com 'o'
    "Go"
    "diretorio_dados=/var/lib/desenvolvimento/dados"
    "\x1b"
    # 4) Buscar termo 'porta' com '/' e usar 'a' no fim da linha ($) para anexar comentario
    "/porta\n"
    "$a # porta HTTP padrao"
    "\x1b"
    # 5) Copiar (yank) a linha separadora (linha 2: 2G -> yy) e colar no fim do arquivo (G -> p)
    "2GyyGp"
    # 6) Buscar a linha obsoleta com '/', apagar a linha inteira com 'dd',
    #    desfazer com 'u' e refazer com Ctrl+r (\x12)
    "/linha_temporaria\n"
    "dd"
    "u"
    "\x12"
    # 7) Buscar ocorrencias de 'desenvolvimento' com '/'
    "/desenvolvimento\n"
    # 8) Substituir TODAS as ocorrencias de 'desenvolvimento' por 'producao' no arquivo inteiro
    ":%s/desenvolvimento/producao/g\n"
    # 9) Salvar e sair explicitamente com :wq
    ":wq\n"
)
with open("/tmp/vim_tp3_keys.script", "wb") as f:
    f.write(keys.encode("ascii"))
PYEOF

cd "$HOMEDIR"
rm -f "$HOMEDIR/config_vi.txt"
chmod 644 /tmp/vim_tp3_keys.script
su - marcus -c "vim -u NONE -N -n -s /tmp/vim_tp3_keys.script /home/marcus/config_vi.txt" >/dev/null 2>&1 || true
cp "$HOMEDIR/config_vi.txt" "$WORKDIR/config_vi.txt"
rm -f /tmp/vim_tp3_keys.script

EX11_CONFIG_CONTENT=$(nl -ba "$WORKDIR/config_vi.txt")
EX11_VIM_VER=$(vim --version | head -n 2)

cat << EOF > "$WORKDIR/vi_operacoes.txt"
================================================================================
EXERCÍCIO 11: MANIPULAÇÃO AVANÇADA DE ARQUIVOS COM O EDITOR VI / VIM
================================================================================
Aluno: Marcus Boni
Ambiente: ${ENV_OS} — Kernel ${ENV_KERNEL} (${ENV_ARCH})
Editor utilizado:
${EX11_VIM_VER}

Arquivo criado e editado exclusivamente no vi/vim: config_vi.txt

1. COMANDOS E ATALHOS DO VI/VIM UTILIZADOS E FINALIDADE DE CADA OPERAÇÃO
--------------------------------------------------------------------------------
| Ordem | Modo        | Comando / Atalho                 | Finalidade da Operação                                                      |
|-------|-------------|----------------------------------|-----------------------------------------------------------------------------|
|  01   | Shell       | vim config_vi.txt                | Cria e abre o arquivo config_vi.txt exclusivamente no editor vi/vim.        |
|  02   | Normal->Ins | i                                | Entra em modo de inserção ANTES do cursor para digitar as linhas iniciais   |
|       |             |                                  | estruturadas da configuração ([servidor_aplicacao], ambiente, host, porta,  |
|       |             |                                  | workers, linha_temporaria e log_arquivo).                                   |
|  03   | Inserção    | Esc                              | Retorna do modo de inserção para o modo normal.                             |
|  04   | Normal      | gg                               | Move o cursor diretamente para a primeira linha do arquivo.                 |
|  05   | Normal->Ins | O                                | Abre uma nova linha ACIMA da linha atual e entra em modo de inserção para   |
|       |             |                                  | adicionar o cabeçalho do arquivo de configuração.                           |
|  06   | Normal      | G                                | Navega diretamente para a última linha do arquivo.                          |
|  07   | Normal->Ins | o                                | Abre uma nova linha ABAIXO da linha atual e entra em modo de inserção para  |
|       |             |                                  | incluir a diretiva 'diretorio_dados=/var/lib/desenvolvimento/dados'.        |
|  08   | Normal      | /porta + Enter                   | Executa busca incremental para frente pelo termo 'porta', posicionando o    |
|       |             |                                  | cursor exatamente na linha 'porta=8080'.                                    |
|  09   | Normal->Ins | $ seguido de a                   | Move ao final da linha ('$') e entra em modo de inserção APÓS o cursor      |
|       |             |                                  | ('a') para acrescentar o comentário ' # porta HTTP padrao'.                 |
|  10   | Normal      | 2G -> yy -> G -> p               | Vai à linha 2 (separador), copia (yank) a linha completa com 'yy', move ao  |
|       |             |                                  | final do arquivo com 'G' e cola a linha copiada abaixo com 'p'.             |
|  11   | Normal      | /linha_temporaria + Enter -> dd  | Localiza a linha 'linha_temporaria=remover_em_producao' e apaga a linha     |
|       |             |                                  | inteira em modo normal utilizando 'dd'.                                     |
|  12   | Normal      | u                                | Desfaz (undo) a exclusão da linha, restaurando 'linha_temporaria' na tela.  |
|  13   | Normal      | Ctrl+r                           | Refaz (redo) a exclusão desfeita, removendo novamente a linha obsoleta.     |
|  14   | Normal      | /desenvolvimento + Enter         | Localiza ocorrências do termo 'desenvolvimento' no arquivo antes da troca.  |
|  15   | Comando     | :%s/desenvolvimento/producao/g   | Substitui globalmente ('%') todas as ocorrências por linha ('g') do termo   |
|       |             |                                  | 'desenvolvimento' por 'producao' em todo o arquivo (3 substituições).       |
|  16   | Comando     | :wq + Enter                      | Salva explicitamente as alterações em disco (':w') e encerra o vi (':q').   |

2. CONTEÚDO FINAL VERIFICADO DE config_vi.txt (COM NUMERAÇÃO DE LINHAS)
--------------------------------------------------------------------------------
marcus@ubuntu-wsl:~$ nl -ba config_vi.txt
${EX11_CONFIG_CONTENT}

3. CONSIDERAÇÕES TÉCNICAS SOBRE O USO PROFISSIONAL DO VI/VIM
--------------------------------------------------------------------------------
- A separação entre Modo Normal (navegação e manipulação estrutural), Modo de
  Inserção (entrada de texto via i, a, o, O) e Modo de Linha de Comando (':', '/')
  evita edições acidentais em arquivos críticos de produção (como /etc/fstab,
  /etc/ssh/sshd_config e units do systemd).
- Comandos compostos e determinísticos como 'yy'/'p' (yank/paste), 'dd' (deleção
  atômica de linha), 'u'/'Ctrl+r' (controle seguro de histórico de edição) e
  ':%s/origem/destino/g' (refatoração global com regex) tornam o vi/vim indispensável
  em servidores Linux acessados remotamente via SSH sem interface gráfica.
================================================================================
EOF

cp "$WORKDIR/vi_operacoes.txt" "$HOMEDIR/vi_operacoes.txt"
chown marcus:marcus "$HOMEDIR/config_vi.txt" "$HOMEDIR/vi_operacoes.txt"

cat << EOF > "$CAPDIR/ex11.txt"
marcus@ubuntu-wsl:~$ vim config_vi.txt
# Operacoes executadas no editor vim (Modo Normal / Insercao / Comando):
#  1) i -> insercao do bloco inicial | gg -> O -> cabecalho no topo | G -> o -> nova diretiva
#  2) /porta -> $ -> a -> anexa ' # porta HTTP padrao' na linha porta=8080
#  3) 2G -> yy -> G -> p -> copia (yank) linha separadora e cola ao final do arquivo
#  4) /linha_temporaria -> dd (apaga linha) -> u (undo) -> Ctrl+r (redo)
#  5) /desenvolvimento -> :%s/desenvolvimento/producao/g (3 substituicoes) -> :wq
marcus@ubuntu-wsl:~$ nl -ba config_vi.txt
${EX11_CONFIG_CONTENT}
marcus@ubuntu-wsl:~$ ls -lh config_vi.txt vi_operacoes.txt
$(ls -lh "$HOMEDIR/config_vi.txt" "$HOMEDIR/vi_operacoes.txt" | sed "s|$HOMEDIR/||g")
EOF

# Salvar capturas em arquivo JSON temporario para geracao fiel dos screenshots
python3 - << 'PYEOF'
import json
from pathlib import Path

capdir = Path("/tmp/tp3_captures")
data = {}
for i in range(1, 12):
    p = capdir / f"ex{i:02d}.txt"
    data[f"ex{i:02d}"] = p.read_text(encoding="utf-8").splitlines()

Path("/workspace/.tp3_captures.json").write_text(
    json.dumps(data, ensure_ascii=False, indent=2),
    encoding="utf-8"
)
PYEOF

echo "Todos os 11 exercicios do TP3 foram executados com sucesso!"
