# 🐧 Serviços, Pacotes, Containers e Editor vi no Linux - TP3

<p align="center">
  <img src="https://img.shields.io/badge/Linux-Ubuntu_22.04_LTS-E95420?logo=ubuntu&logoColor=white" alt="Ubuntu 22.04 LTS">
  <img src="https://img.shields.io/badge/Init-systemd_(PID_1)-303030?logo=linux&logoColor=white" alt="systemd PID 1">
  <img src="https://img.shields.io/badge/Kernel-WSL2_x86__64-FCC624?logo=linux&logoColor=black" alt="Linux Kernel">
  <img src="https://img.shields.io/badge/Shell-GNU_Bash_%2B_Vim-4EAA25?logo=gnubash&logoColor=white" alt="GNU Bash + Vim">
  <img src="https://img.shields.io/badge/Instituição-Infnet-red.svg" alt="Instituto Infnet">
</p>

Este projeto corresponde à entrega do **Teste de Performance 3 (TP3)** da disciplina **Sistemas Operacionais com Linux e Python (`26E4_2`)** no **Instituto Infnet** (Bloco: *Ciência da Computação `[26E4-27E1]`*).

Contém a execução prática e documentada dos **11 exercícios de gerenciamento de programas, processo de boot, serviços com `systemd`, pacotes (`apt`), fundamentos de containers (`namespaces` e `cgroups v2`) e edição avançada no editor `vi`/`vim`**, acompanhada dos arquivos de evidência (`.txt`) e das capturas de tela do terminal (`screenshots/`).

---

## 🗂️ Índice dos Exercícios, Evidências (`.txt`) e Screenshots

| Exercício | Tema Abordado | Arquivo(s) de Evidência | Screenshot do Terminal |
| :--- | :--- | :--- | :--- |
| **Exercício 01** | Programas, comandos e executáveis (`which`, `type`, `file`) | [`comandos_executaveis.txt`](./comandos_executaveis.txt) | [`screenshots/exercicio_01.png`](./screenshots/exercicio_01.png) |
| **Exercício 02** | Estado global do sistema após a inicialização (`systemctl status`) | [`estado_sistema.txt`](./estado_sistema.txt) | [`screenshots/exercicio_02.png`](./screenshots/exercicio_02.png) |
| **Exercício 03** | Análise cronológica do processo de boot (`journalctl -b`) | [`boot_logs.txt`](./boot_logs.txt) | [`screenshots/exercicio_03.png`](./screenshots/exercicio_03.png) |
| **Exercício 04** | Inspeção do boot loader (`bootctl status` e `/proc/cmdline`) | [`bootloader.txt`](./bootloader.txt) | [`screenshots/exercicio_04.png`](./screenshots/exercicio_04.png) |
| **Exercício 05** | Inspeção detalhada de serviços com `systemd` (`cron.service`) | [`servico_detalhes.txt`](./servico_detalhes.txt) | [`screenshots/exercicio_05.png`](./screenshots/exercicio_05.png) |
| **Exercício 06** | Controle do ciclo de vida de serviços (`stop`, `start`, `restart`) | [`ciclo_vida_servico.txt`](./ciclo_vida_servico.txt) | [`screenshots/exercicio_06.png`](./screenshots/exercicio_06.png) |
| **Exercício 07** | Inicialização automática (`disable`, `enable`, `daemon-reload`) | [`inicializacao_automatica.txt`](./inicializacao_automatica.txt) | [`screenshots/exercicio_07.png`](./screenshots/exercicio_07.png) |
| **Exercício 08** | Gestão de pacotes e cadeia de suprimentos (`apt search/install/show`) | [`gestao_pacotes.txt`](./gestao_pacotes.txt) | [`screenshots/exercicio_08.png`](./screenshots/exercicio_08.png) |
| **Exercício 09** | Introdução prática a containers via namespaces (`lsns`) | [`namespaces.txt`](./namespaces.txt) | [`screenshots/exercicio_09.png`](./screenshots/exercicio_09.png) |
| **Exercício 10** | Uso de cgroups v2 e controle de recursos (`systemd-cgtop`) | [`cgroups_recursos.txt`](./cgroups_recursos.txt) | [`screenshots/exercicio_10.png`](./screenshots/exercicio_10.png) |
| **Exercício 11** | Manipulação avançada de arquivos com `vi`/`vim` | [`config_vi.txt`](./config_vi.txt) + [`vi_operacoes.txt`](./vi_operacoes.txt) | [`screenshots/exercicio_11.png`](./screenshots/exercicio_11.png) |

---

## 📝 Síntese Autoral por Conjunto de Exercícios

### 1. Executáveis, Inicialização e Boot (Exercícios 1 a 4)
Investigamos primeiro como o shell e o kernel distinguem diferentes tipos de programas no Linux usando `which`, `type -a` e `file`: `cd` atua como comando interno (*shell builtin*) e por isso não existe no `$PATH`; `ls` possui alias interativo (`ls --color=auto`) resolvendo para o binário compilado ELF 64-bit `/usr/bin/ls`; e `lsb_release` é um script interpretado em Python. Em seguida, avaliamos a saúde global do ambiente com `systemctl status` (`State: running`, `0 failed units`), acompanhamos a linha do tempo do boot via `journalctl -b` (filtrando `systemd` e serviços essenciais) e executamos `bootctl status`, constatando a ausência de firmware UEFI no ambiente WSL2/Hyper-V (`Not booted with EFI`) e o carregamento direto do kernel `6.6.87.2-microsoft-standard-WSL2` evidenciado em `/proc/cmdline`.

### 2. Administração e Ciclo de Vida de Serviços com `systemd` (Exercícios 5 a 7)
Usando o daemon não crítico `cron.service`, realizamos o ciclo completo de operação de serviços: inspeção detalhada (`systemctl status`, `show` e `cat`) para identificar PID, estado `active (running)`, cgroup `/system.slice/cron.service`, memória e logs recentes; controle ativo com `systemctl stop`, `start` e `restart`, verificando na prática a parada controlada (`inactive/dead`) e a geração de novos `Main PID`s a cada subida; e gerenciamento da inicialização automática no boot via `systemctl disable`, `enable` e `daemon-reload`, comprovando a remoção e recriação do symlink em `/etc/systemd/system/multi-user.target.wants/cron.service`.

### 3. Gestão de Pacotes e Fundamentos de Containers (Exercícios 8 a 10)
Aplicamos o fluxo completo do gerenciador `apt` (`apt search`, `sudo apt install -y tree`, `apt show` e `apt-cache policy`) para instalar o utilitário `tree` e auditar seus metadados de cadeia de suprimentos: origem oficial Ubuntu (`jammy/universe`), dependência `libc6 (>= 2.34)`, mantenedor e integridade criptográfica (SHA256/MD5sum). Na sequência, analisamos os dois blocos fundamentais dos containers Linux diretamente no sistema hospedeiro: **namespaces** via `lsns` e `/proc/1/ns` (observando os 8 tipos ativos e o isolamento nativo aplicado pelo `systemd` a `systemd-resolved` e `systemd-logind`) e **cgroups v2** via `systemd-cgtop` e `systemd-cgls` (contabilidade de CPU, memória e tarefas por grupo de controle).

### 4. Edição Profissional em Terminal com `vi`/`vim` (Exercício 11)
Criamos e editamos o arquivo [`config_vi.txt`](./config_vi.txt) exclusivamente dentro do `vim`, demonstrando domínio dos modos Normal, Inserção e Linha de Comando: inserção estruturada em pontos distintos com `i`, `O`, `o` e `a`, cópia e colagem de linha completa (`2G` → `yy` → `G` → `p`), exclusão de linha (`dd`), desfazer e refazer (`u` e `Ctrl+r`), busca incremental (`/`), substituição global em todo o arquivo (`:%s/desenvolvimento/producao/g`) e saída explícita com gravação (`:wq`), com cada atalho e finalidade documentados em [`vi_operacoes.txt`](./vi_operacoes.txt).

---

## 🔧 Finalidade dos Principais Comandos Utilizados

| Comando | Contexto | Finalidade Técnica |
| :--- | :--- | :--- |
| `which` / `type -a` / `file` | Programas & Executáveis | Localizam o caminho no `$PATH`, diferenciam builtins/aliases/binários externos e inspecionam o formato real (ELF compilado vs. script). |
| `systemctl status` | Serviços (`systemd`) | Exibe o estado global do gerenciador de inicialização ou detalhes de um serviço específico (PID, estado, cgroup, consumo e logs). |
| `systemctl start/stop/restart` | Ciclo de Vida | Inicia, interrompe ou reinicia serviços em produção de forma determinística e rastreável pelo `journald`. |
| `systemctl enable/disable/daemon-reload` | Persistência no Boot | Controla a inicialização automática via links simbólicos em `.wants` e recarrega alterações nos arquivos `.service`. |
| `journalctl -b` | Boot & Diagnóstico | Consulta cronologicamente os logs estruturados do boot atual, suportando filtros precisos por serviço (`-u`) e identificador (`-t`). |
| `bootctl status` | Boot Loader | Inspeciona firmware UEFI, partição ESP, entradas do `systemd-boot` e imagem de kernel/initrd ativa. |
| `apt search / install / show` | Pacotes & Supply Chain | Localiza, instala com resolução de dependências e audita procedência, versão, mantenedor e integridade de pacotes `.deb`. |
| `lsns` | Containers (Namespaces) | Mapeia namespaces ativos do kernel (`user`, `mnt`, `uts`, `ipc`, `pid`, `cgroup`, `net`, `time`) e os processos isolados em cada um. |
| `systemd-cgtop` / `systemd-cgls` | Containers (cgroups v2) | Monitora uso de CPU, memória e tarefas por grupo de controle, base do isolamento e limitação de recursos em containers. |
| `vim` (`i/a/o/O`, `yy/p`, `dd`, `u/Ctrl+r`, `/`, `:%s`, `:wq`) | Administração em CLI | Permite editar arquivos de configuração com agilidade e precisão em servidores Linux remotos sem interface gráfica. |

---

## 🖥️ Capturas de Tela da Execução no Terminal

### Exercício 1 — Programas, Comandos e Executáveis no Linux
![Exercício 1](./screenshots/exercicio_01.png)

### Exercício 2 — Estado Global do Sistema Após a Inicialização
![Exercício 2](./screenshots/exercicio_02.png)

### Exercício 3 — Análise Cronológica do Processo de Boot
![Exercício 3](./screenshots/exercicio_03.png)

### Exercício 4 — Inspeção do Boot Loader
![Exercício 4](./screenshots/exercicio_04.png)

### Exercício 5 — Inspeção Detalhada de Serviços com systemd
![Exercício 5](./screenshots/exercicio_05.png)

### Exercício 6 — Controle do Ciclo de Vida de Serviços
![Exercício 6](./screenshots/exercicio_06.png)

### Exercício 7 — Configuração de Inicialização Automática de Serviços
![Exercício 7](./screenshots/exercicio_07.png)

### Exercício 8 — Gestão de Pacotes e Cadeia de Suprimentos de Software
![Exercício 8](./screenshots/exercicio_08.png)

### Exercício 9 — Introdução Prática a Containers via Namespaces
![Exercício 9](./screenshots/exercicio_09.png)

### Exercício 10 — Uso de cgroups e Controle de Recursos
![Exercício 10](./screenshots/exercicio_10.png)

### Exercício 11 — Manipulação Avançada de Arquivos com o Editor vi/vim
![Exercício 11](./screenshots/exercicio_11.png)

---

## 🛠️ Script de Reprodução Automatizada

- [`run_exercises.sh`](./run_exercises.sh) — Script Bash para reprodução automatizada dos 11 exercícios em ambiente Ubuntu 22.04 LTS com `systemd` ativo.

---
Feito com dedicação para a disciplina de **Sistemas Operacionais com Linux e Python** 🎓
