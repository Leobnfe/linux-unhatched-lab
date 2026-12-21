# Linux CLI — Permissions, Ownership, and File Management

Hands-on practice covering scoped administrative execution with `sudo`, symbolic and octal file permissions, ownership changes, and file/directory CRUD operations.

**Author:** Leonardo Garcia  
**Training:** NDG Linux Unhatched (Cisco Networking Academy) — complementary practice for AWS re/Start (Escola da Nuvem)  
**Date:** December 21, 2026  
**Environment:** Local Ubuntu Linux VM (`VirtualBox`, `lgarcia@kernel`)  
**LPI 010-160 alignment:** Objectives 2.4, 5.1, and 5.3  

## 1. Objective

Validate foundational access-control and file-management operations required to administer Linux servers without a graphical interface: executing administrative commands selectively with `sudo`, modifying file permissions (`chmod`) and ownership (`chown`), reading resulting metadata with `ls -l`, and creating, copying, renaming, inspecting, and permanently removing files and directories.

## 2. Filesystem Overview

```mermaid
flowchart TD
    root["/"] --> home["/home"]
    home --> user["/home/lgarcia (~)"]
    user --> lab02["lab-02"]
    lab02 --> deploy["deploy.sh"]
    lab02 --> pem["chave-teste.pem"]
    user --> projeto["projeto"]
    projeto --> app["app"]
    app --> env["config.env"]
    projeto --> backup["backup"]
    backup --> bak["config.env.bak"]
    projeto --> logs["logs"]
    logs --> applog["app.log (removed)"]
```

The diagram summarizes the isolated lab directories created under `/home/lgarcia` (`~`) to validate permissions and ownership (`~/lab-02`) alongside the project tree used for file and directory operations (`~/projeto`), including the log file removed at the end of the exercise.

## 3. Environment Configuration

| Setting | Configuration |
| :--- | :--- |
| Operating system | Ubuntu Linux 26.04.1 LTS (VirtualBox local VM) |
| Hostname | `kernel` |
| Lab user | `lgarcia` |
| Home directory | `/home/lgarcia` (`~`) |
| Target lab directories | `~/lab-02` and `~/projeto` |
| Interface | Command-line interface (CLI / Bash) |
| Core commands practiced | `sudo`, `ls` (`-l`, `-R`), `chmod`, `chown`, `mkdir -p`, `touch`, `cp`, `mv`, `rm` |
| Pre-capture preparation | `sudo -v` (credential caching to keep the password prompt out of the capture) |

## 4. Implementation and Evidence

> All terminal screenshots were captured directly from the isolated local Ubuntu VM reproducing the NDG Linux Unhatched exercises. See the [evidence index](Evidence-index.md) for capture details. No public IP addresses, account IDs, or personal credentials appear in the captures.

### 4.1. Permissions (`chmod`) and ownership (`chown`)

I created `~/lab-02` and generated two empty files (`deploy.sh` and `chave-teste.pem`) with `touch`, inspecting the baseline permissions and ownership via `ls -l`. I then enabled owner execution on `deploy.sh` with symbolic notation (`chmod u+x`), restricted `chave-teste.pem` to owner read-only access with octal notation (`chmod 400`), transferred ownership of `deploy.sh` to `root:root` using `sudo chown`, checked the intermediate state with `ls -l`, and finally restored ownership back to `lgarcia:lgarcia`.

```bash
mkdir -p ~/lab-02 && cd ~/lab-02
touch deploy.sh chave-teste.pem
ls -l

chmod u+x deploy.sh
chmod 400 chave-teste.pem
sudo chown root:root deploy.sh
ls -l

sudo chown lgarcia:lgarcia deploy.sh
ls -l
```

<details>
<summary>View permissions and ownership evidence</summary>

![Permissions and ownership changes with chmod and chown](screenshots/01-permissions-chmod-chown.png)

</details>

### 4.2. File and directory CRUD workflow

I created the `projeto` directory tree with brace expansion (`mkdir -p projeto/{app,logs,backup}`), generated `app/config.env` and `logs/temp.log` with `touch`, created a backup copy at `backup/config.env.bak` with `cp`, and renamed `logs/temp.log` to `logs/app.log` with `mv`. I verified the structure recursively using `ls -R`, permanently deleted `logs/app.log` with `rm`, and ran `ls -R` again to confirm the final state.

```bash
mkdir -p projeto/{app,logs,backup} && cd projeto
touch app/config.env logs/temp.log
cp app/config.env backup/config.env.bak
mv logs/temp.log logs/app.log
ls -R

rm logs/app.log
ls -R
```

<details>
<summary>View file and directory management evidence</summary>

![File and directory CRUD workflow with mkdir, cp, mv, rm, and ls -R](screenshots/02-crud-files-and-directories.png)

</details>

## 5. Key Reference

| Command / Mode | Behavior | Example |
| :--- | :--- | :--- |
| `sudo` | Runs a single command with elevated privileges without staying logged in as `root` | `sudo chown root:root deploy.sh` |
| `chmod u+x` | Symbolic mode: adds execute (`x`) permission to the owner (`u`) while preserving other bits | `chmod u+x deploy.sh` |
| `chmod 400` | Octal mode: grants read-only access exclusively to the file owner (`-r--------`) | `chmod 400 chave-teste.pem` |
| `chown` | Changes user and group ownership (`owner:group`) of a file or directory | `sudo chown lgarcia:lgarcia deploy.sh` |
| `mkdir -p` | Creates nested or sibling directories in a single call without failing if they exist | `mkdir -p projeto/{app,logs,backup}` |
| `touch` | Creates empty files or updates modification timestamps | `touch app/config.env logs/temp.log` |
| `cp` | Copies files to a target path (`-r` required for directories) | `cp app/config.env backup/config.env.bak` |
| `mv` | Moves or renames files and directories | `mv logs/temp.log logs/app.log` |
| `rm` | Permanently removes files (bypasses any trash bin; `-r` for directories) | `rm logs/app.log` |
| `ls -R` | Lists directory contents recursively across subdirectories | `ls -R` |

**Permission string layout (`ls -l`):** 1st character is the entry type (`-`, `d`, `l`), followed by owner (`user`), group (`group`), and others (`other`) triads (`r` read, `w` write, `x` execute).

**Octal values:** `4` read (`r--`) | `2` write (`-w-`) | `1` execute (`--x`) | `0` no permission (`---`).

**Common administration modes:** `755` (`rwxr-xr-x`) executable scripts/directories | `750` (`rwxr-x---`) restricted scripts | `644` (`rw-r--r--`) regular text/config files | `400` (`r--------`) SSH private keys (`.pem`).

## 6. Cloud / AWS Context

Managing Amazon EC2 Linux instances requires strict adherence to least privilege and careful file operations over SSH. OpenSSH rejects private keys (`.pem`) with overly permissive access flags, making `chmod 400` mandatory before connecting via `ssh -i`. In day-to-day server maintenance, scoping elevated tasks with `sudo`, maintaining accurate ownership with `chown`, creating `.bak` copies before edits, and double-checking targets prior to running `rm` reduce both security exposure and irreversible deletion risks on headless systems.

## 7. Results and Conclusions

- `chave-teste.pem` transitioned from `-rw-rw-r--` (`lgarcia lgarcia`) to `-r--------` (`400`) after `chmod 400`, restricting access solely to the owner.
- `deploy.sh` transitioned from `-rw-rw-r--` (`lgarcia lgarcia`) to executable `-rwxrw-r--` under `root root` and returned to `lgarcia lgarcia` with the execution bit intact after restoring ownership.
- Under `~/projeto`, the first `ls -R` confirmed `app/config.env`, `backup/config.env.bak`, and the renamed `logs/app.log`; after `rm logs/app.log`, the second `ls -R` confirmed `app` and `backup` remained intact while `./logs` was empty.
