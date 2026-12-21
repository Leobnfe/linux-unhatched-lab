# Linux CLI — I/O Redirection, `vi` Editor, and Bash Scripting

Hands-on practice covering standard streams (`STDIN`, `STDOUT`, `STDERR`), file redirection operators, modal editing with `vi`, and building an executable Bash system-check script.

**Author:** Leonardo Garcia  
**Training:** NDG Linux Unhatched (Cisco Networking Academy) — complementary practice for AWS re/Start (Escola da Nuvem)  
**Date:** December 21, 2026  
**Environment:** Local Ubuntu Linux VM (`VirtualBox`, `lgarcia@kernel`)  
**LPI 010-160 alignment:** Objectives 3.2 and 3.3  

## 1. Objective

Validate core automation and shell I/O fundamentals required to work efficiently on headless Linux servers: controlling standard input, output, and error streams (`<`, `>`, `>>`, `2>`), creating and editing a script file inside the `vi` modal editor, granting owner execution permission (`chmod u+x`), and running a lightweight Bash diagnostic script (`sys_check.sh`) without elevated privileges.

## 2. Filesystem Overview

```mermaid
flowchart TD
    root["/"] --> home["/home"]
    home --> user["/home/lgarcia (~)"]
    user --> lab04["lab-04"]
    lab04 --> saida["saida.txt"]
    lab04 --> erros["erros.txt"]
    lab04 --> script["sys_check.sh (+x)"]
```

The diagram summarizes the isolated lab directory created under `/home/lgarcia` (`~`) to store the redirection test files (`saida.txt` and `erros.txt`) alongside the executable system-check script (`sys_check.sh`).

## 3. Environment Configuration

| Setting | Configuration |
| :--- | :--- |
| Operating system | Ubuntu Linux 26.04.1 LTS (VirtualBox local VM) |
| Hostname | `kernel` |
| Lab user | `lgarcia` |
| Home directory | `/home/lgarcia` (`~`) |
| Target lab directory | `~/lab-04` |
| Interface | Command-line interface (CLI / Bash) |
| Core commands practiced | `echo`, `cat`, `wc -l`, `ls`, `vi`, `chmod u+x`, `date`, `whoami`, `hostname`, `uptime -p`, `ps`, `df -h` |
| Privilege level | Regular user only (no `sudo` required) |

## 4. Implementation and Evidence

> All terminal screenshots were captured directly from the isolated local Ubuntu VM reproducing the NDG Linux Unhatched exercises. See the [evidence index](Evidence-index.md) for capture details. No public IP addresses, account IDs, or personal credentials appear in the captures.

### 4.1. I/O redirection and standard streams (`<`, `>`, `>>`, `2>`)

I created `~/lab-04`, wrote an initial line to `saida.txt` using `>`, overwrote it with a second `>` redirection, and appended a third line with `>>`. After confirming the contents with `cat`, I passed `saida.txt` into `wc -l` via `STDIN` redirection (`<`), then triggered a missing-file error on `ls` and captured `STDERR` into `erros.txt` using `2>` before reading it back with `cat`.

```bash
mkdir -p ~/lab-04 && cd ~/lab-04

echo "Linha 1: inicio" > saida.txt
echo "Linha 2: substituida" > saida.txt
echo "Linha 3: anexada" >> saida.txt
cat saida.txt
wc -l < saida.txt
ls arquivo_inexistente 2> erros.txt
cat erros.txt
```

<details>
<summary>View I/O redirection evidence</summary>

![I/O redirection and standard streams using >, >>, <, and 2>](screenshots/01-io-redirection-and-streams.png)

</details>

### 4.2. Creating and inspecting `sys_check.sh` in `vi`

I opened `sys_check.sh` inside `vi`, switched between Normal mode and Insert mode (`i` / `Esc`) to write a seven-line Bash script covering timestamp, user/host, uptime, process count, and root disk usage, removed accidental leftover characters, ensured proper spacing in `df -h /`, saved the file with `:wq`, and reopened it to confirm the clean final layout (`7 lines, 209 bytes`).

```bash
vi sys_check.sh
```

```bash
#!/bin/bash
echo "=== System Check ==="
echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo "User: $(whoami) \vert{} Host:$(hostname)"
echo "Uptime: $(uptime -p)"
echo "Processes: $(ps -e --no-headers | wc -l)"
df -h /
```

<details>
<summary>View vi editor evidence</summary>

![sys_check.sh script opened in vi showing 7 lines and 209 bytes](screenshots/02-vi-edit-sys-check.png)

</details>

### 4.3. Execution permissions and running `sys_check.sh`

Returning to the terminal, I enabled owner execution with `chmod u+x sys_check.sh`, verified the updated permission string (`-rwxrw-r--`) via `ls -l`, printed the script contents with `cat`, and executed `./sys_check.sh`.

```bash
chmod u+x sys_check.sh
ls -l sys_check.sh
cat sys_check.sh
./sys_check.sh
```

<details>
<summary>View script execution evidence</summary>

![Setting executable permission and running sys_check.sh](screenshots/03-sys-check-execution.png)

</details>

## 5. Key Reference

| Operator / Command | Behavior | Example |
| :--- | :--- | :--- |
| `>` | Redirects `STDOUT` (FD `1`) to a file, overwriting existing contents | `echo "Linha 2: substituida" > saida.txt` |
| `>>` | Redirects `STDOUT` (FD `1`) to a file, appending to the end | `echo "Linha 3: anexada" >> saida.txt` |
| `<` | Redirects a file into `STDIN` (FD `0`) | `wc -l < saida.txt` |
| `2>` | Redirects `STDERR` (FD `2`) separately from normal output | `ls arquivo_inexistente 2> erros.txt` |
| `vi` (`i`, `Esc`, `dd`, `:wq`, `:q!`) | Modal terminal editor: Insert (`i`), Normal (`Esc`), delete line (`dd`), save & quit (`:wq`), quit without saving (`:q!`) | `vi sys_check.sh` |
| `#!/bin/bash` | Shebang defining the interpreter used when executing the script directly | First line of `sys_check.sh` |
| `$(command)` | Command substitution inserting a command's output inside a string | `echo "Processes: $(ps -e --no-headers \| wc -l)"` |
| `df -h /` | Reports disk size, usage, and available space on `/` in human-readable units | `df -h /` |

**Standard file descriptors:** `0` (`STDIN`) standard input | `1` (`STDOUT`) standard output | `2` (`STDERR`) standard error.

**Default Ubuntu `vi` note:** On minimal `vi` compatibility mode (`vim.tiny`), entering Insert mode may not display an `-- INSERT --` status indicator at the bottom bar.

## 6. Cloud / AWS Context

Redirecting output and error streams reliably is foundational when automating jobs and capturing logs on Amazon EC2 instances (such as separating normal run logs from error logs in scheduled tasks). Proficiency with `vi` remains essential because minimal server images and recovery environments almost always include `vi` even when GUI or friendly editors are absent. Combining read-only status commands (`date`, `whoami`, `hostname`, `uptime -p`, `ps`, `df -h /`) inside a small executable script turns repetitive manual health checks into a repeatable operational baseline before checking deeper service logs or restarting components.

## 7. Results and Conclusions

- `cat saida.txt` confirmed that `>` overwrote `Linha 1: inicio` with `Linha 2: substituida` and `>>` appended `Linha 3: anexada`; `wc -l < saida.txt` returned `2`.
- `ls arquivo_inexistente 2> erros.txt` redirected the error cleanly without printing it on screen, and `cat erros.txt` displayed `ls: não é possível acessar 'arquivo_inexistente': Arquivo ou diretório inexistente`.
- `vi sys_check.sh` verified the saved script at `7 lines, 209 bytes` with valid syntax and spacing on `df -h /`.
- `ls -l sys_check.sh` confirmed owner execution (`-rwxrw-r-- 1 lgarcia lgarcia 209 Dec 21 14:12 sys_check.sh`), and `./sys_check.sh` completed cleanly (`Date: 2026-12-21 14:15:31`, `User: lgarcia | Host: kernel`, `Uptime: up 2 hours, 5 minutes`, `Processes: 249`, `/dev/sda2` at `11G` used / `27G` available / `29%` on `/`).
