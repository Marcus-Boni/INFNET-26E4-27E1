# 🐧 Assessment (AT) — Sistemas Operacionais com Linux e Python (`26E4_2`)

<p align="center">
  <img src="https://img.shields.io/badge/Linux-Ubuntu_22.04_LTS-E95420?logo=ubuntu&logoColor=white" alt="Ubuntu 22.04 LTS">
  <img src="https://img.shields.io/badge/Init-systemd_(PID_1)-303030?logo=linux&logoColor=white" alt="systemd PID 1">
  <img src="https://img.shields.io/badge/Python-multiprocessing_%2B_asyncio-3776AB?logo=python&logoColor=white" alt="Python Parallel">
  <img src="https://img.shields.io/badge/Docker-python:3.11--slim-2496ED?logo=docker&logoColor=white" alt="Docker">
  <img src="https://img.shields.io/badge/Instituição-Infnet-red.svg" alt="Instituto Infnet">
</p>

Entrega completa do **Assessment (AT)** da disciplina **Sistemas Operacionais com Linux e Python (`26E4_2`)** no **Instituto Infnet** (Graduação em Engenharia de Software).

Reúne a execução real e documentada dos **12 exercícios** em ambiente Linux (`Ubuntu 22.04.5 LTS` com `systemd` como PID 1 e `Docker Engine`), integrando administração de processos, filesystem, pipelines, kernel/escalonamento, `sysfs`, armazenamento, `systemd`, pacotes (`apt`), containers, sinais, paralelismo CPU-bound em Python (`multiprocessing.Pool` + chunking + log contínuo + 24 tarefas `asyncio`) e containerização completa com Docker.

---

## 📄 Relatórios e Código-Fonte Principais

- **DOCX Editável (padrão institucional Infnet)**: [`marcus_boni_AT_Linux.docx`](./marcus_boni_AT_Linux.docx)
- **PDF Espelhado para Entrega**: [`Relatorio_Final_AT_Linux.pdf`](./Relatorio_Final_AT_Linux.pdf)
- **Aplicação Python Monte Carlo (Ex 11 e Ex 12)**: [`src/monte_carlo_pi.py`](./src/monte_carlo_pi.py)
- **Containerização Docker (Ex 12)**: [`Dockerfile`](./Dockerfile)
- **Logs Contínuos Persistidos**: [`logs/montecarlo_nativo.log`](./logs/montecarlo_nativo.log) e [`logs/montecarlo_docker.log`](./logs/montecarlo_docker.log)

---

## 🗂️ Índice dos 12 Exercícios, Evidências (`.txt`) e Screenshots

| Exercício | Tema Abordado | Evidência (`.txt`) | Screenshot |
| :--- | :--- | :--- | :--- |
| **Exercício 01** | Inspeção inicial do sistema e processos ativos | [`evidencias/ex01_inspecao_sistema.txt`](./evidencias/ex01_inspecao_sistema.txt) | [`screenshots/exercicio_01.png`](./screenshots/exercicio_01.png) |
| **Exercício 02** | Navegação avançada e inspeção de arquivos (`/etc`, `/var/log`) | [`evidencias/ex02_navegacao_inspecao.txt`](./evidencias/ex02_navegacao_inspecao.txt) | [`screenshots/exercicio_02.png`](./screenshots/exercicio_02.png) |
| **Exercício 03** | Pipelines em segundo plano e controle de processos | [`evidencias/ex03_pipelines_processos.txt`](./evidencias/ex03_pipelines_processos.txt) | [`screenshots/exercicio_03.png`](./screenshots/exercicio_03.png) |
| **Exercício 04** | Kernel, camadas de abstração e prioridades de escalonamento | [`evidencias/ex04_kernel_prioridades.txt`](./evidencias/ex04_kernel_prioridades.txt) | [`screenshots/exercicio_04.png`](./screenshots/exercicio_04.png) |
| **Exercício 05** | Infraestrutura de dispositivos e `sysfs` (`/sys/block`, `/sys/class`) | [`evidencias/ex05_sysfs_dispositivos.txt`](./evidencias/ex05_sysfs_dispositivos.txt) | [`screenshots/exercicio_05.png`](./screenshots/exercicio_05.png) |
| **Exercício 06** | Particionamento, sistemas de arquivos e processos associados | [`evidencias/ex06_particionamento_fs.txt`](./evidencias/ex06_particionamento_fs.txt) | [`screenshots/exercicio_06.png`](./screenshots/exercicio_06.png) |
| **Exercício 07** | Inicialização do sistema e serviços `systemd` | [`evidencias/ex07_systemd_servicos.txt`](./evidencias/ex07_systemd_servicos.txt) | [`screenshots/exercicio_07.png`](./screenshots/exercicio_07.png) |
| **Exercício 08** | Gerenciamento de pacotes (`apt`/`dpkg`) e impacto no sistema | [`evidencias/ex08_gerenciamento_pacotes.txt`](./evidencias/ex08_gerenciamento_pacotes.txt) | [`screenshots/exercicio_08.png`](./screenshots/exercicio_08.png) |
| **Exercício 09** | Containers, isolamento (`namespaces`/`cgroups`) e monitoramento | [`evidencias/ex09_containers_isolamento.txt`](./evidencias/ex09_containers_isolamento.txt) | [`screenshots/exercicio_09.png`](./screenshots/exercicio_09.png) |
| **Exercício 10** | Processos, sinais (`SIGSTOP`, `SIGCONT`, `SIGTERM`) e controle manual | [`evidencias/ex10_sinais_controle.txt`](./evidencias/ex10_sinais_controle.txt) | [`screenshots/exercicio_10.png`](./screenshots/exercicio_10.png) |
| **Exercício 11** | Paralelismo em Python (Monte Carlo + `asyncio`) e monitoramento | [`evidencias/ex11_montecarlo_paralelo.txt`](./evidencias/ex11_montecarlo_paralelo.txt) | [`screenshots/exercicio_11.png`](./screenshots/exercicio_11.png) |
| **Exercício 12** | Integração total: Monte Carlo paralelo containerizado em Docker | [`evidencias/ex12_montecarlo_docker.txt`](./evidencias/ex12_montecarlo_docker.txt) | [`screenshots/exercicio_12.png`](./screenshots/exercicio_12.png) |

---

## 📊 Resultados Principais — Monte Carlo em Python (Exercícios 11 e 12)

| Cenário | Ambiente | Amostras | Workers / Blocos | Estimativa de $\pi$ | Tempo Wall-Clock | Observações |
| :--- | :--- | ---: | :--- | :---: | ---: | :--- |
| **Serial (Ex 11)** | Ubuntu 22.04 (Python 3.10) | 32.000.000 | 1 processo | `3.14172675` | `6.8828 s` | Referência sequencial |
| **Paralelo Nativo (Ex 11)** | Ubuntu 22.04 (Python 3.10) | 32.000.000 | 4 workers / 80 × 400k | `3.14158763` | `2.0245 s` | **Speedup 3.40x** (85% eficiência), 24 tasks `asyncio` (jitter máx. `2.23 ms`) |
| **Docker Comparativo (Ex 12)** | `python:3.11-slim` | 32.000.000 | 4 workers / 80 × 400k | `3.14158763` | `1.7647 s` | Mesma precisão exata; overhead de CPU desprezível |
| **Docker Carga Completa (Ex 12)** | `python:3.11-slim` | 100.000.000 | 4 workers / 100 × 1M | `3.14175908` | `5.4660 s` | `399.98% CPU`, `31.66 MiB RAM`, log persistido em volume (`149` linhas) |

---

## 🚀 Como Reproduzir

### Exercício 11 — Execução Nativa (Serial vs. Paralelo)
```bash
python3 -u src/monte_carlo_pi.py \
  --mode both \
  --workers 4 \
  --n-tasks 80 \
  --chunk-size 400000 \
  --async-tasks 24 \
  --log-file logs/montecarlo_nativo.log
```

### Exercício 12 — Build e Execução em Container Docker com Volume Persistido
```bash
docker build -t at-montecarlo:latest .

docker run --rm --name at-ex12-mc \
  -v "$(pwd)/logs:/logs" \
  at-montecarlo:latest \
  --mode parallel --workers 4 --n-tasks 100 --chunk-size 1000000 \
  --async-tasks 24 --log-file /logs/montecarlo_docker.log
```

### Scripts de Automação
- [`run_exercises_1_to_11.sh`](./run_exercises_1_to_11.sh) — Execução real dos Exercícios 1–8, 10 e 11 em Ubuntu 22.04 LTS com `systemd`.
- [`run_exercises_9_and_12.ps1`](./run_exercises_9_and_12.ps1) — Execução real dos Exercícios 9 e 12 com Docker e monitoramento de processos no host Linux.
- [`generate_screenshots_and_pdf.py`](./generate_screenshots_and_pdf.py) — Geração dos 12 screenshots PNG, `marcus_boni_AT_Linux.docx` e `Relatorio_Final_AT_Linux.pdf`.

---

## 🖥️ Capturas de Tela da Execução

### Exercício 1 — Inspeção Inicial do Sistema e Processos Ativos
![Exercício 1](./screenshots/exercicio_01.png)

### Exercício 2 — Navegação Avançada e Inspeção de Arquivos
![Exercício 2](./screenshots/exercicio_02.png)

### Exercício 3 — Pipelines e Controle de Processos
![Exercício 3](./screenshots/exercicio_03.png)

### Exercício 4 — Kernel, Abstrações e Prioridades
![Exercício 4](./screenshots/exercicio_04.png)

### Exercício 5 — Infraestrutura de Dispositivos e `sysfs`
![Exercício 5](./screenshots/exercicio_05.png)

### Exercício 6 — Particionamento, Sistemas de Arquivos e Processos
![Exercício 6](./screenshots/exercicio_06.png)

### Exercício 7 — Inicialização do Sistema e `systemd`
![Exercício 7](./screenshots/exercicio_07.png)

### Exercício 8 — Gerenciamento de Pacotes e Impacto no Sistema
![Exercício 8](./screenshots/exercicio_08.png)

### Exercício 9 — Containers, Isolamento e Monitoramento
![Exercício 9](./screenshots/exercicio_09.png)

### Exercício 10 — Processos, Sinais e Controle Manual
![Exercício 10](./screenshots/exercicio_10.png)

### Exercício 11 — Paralelismo em Python (Monte Carlo + `asyncio`)
![Exercício 11](./screenshots/exercicio_11.png)

### Exercício 12 — Integração Total: Monte Carlo Paralelo em Docker
![Exercício 12](./screenshots/exercicio_12.png)
