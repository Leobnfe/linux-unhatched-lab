# Project 01 — Multi-User Workspace & Least-Privilege Setup

Hands-on Linux RBAC simulation using native POSIX users, groups, `setgid`, `chown`, and `chmod` to enforce least-privilege access on a shared directory and validate both authorized and denied operations.

**Author:** Leonardo Garcia  
**Context:** Applied personal project — complementary practice for AWS re/Start (Escola da Nuvem)  
**Date:** December 25, 2026  
**Environment:** Local Ubuntu Linux VM (`VirtualBox`, `lgarcia@kernel`)  

## 1. Objective

Design and verify a multi-user shared workspace (`/srv/rbac_lab`) following the principle of least privilege without relying on external ACL packages:

- Separate ownership and read-only access using dedicated non-login accounts (`app_writer` and `app_reader`) inside a shared group (`devops_lab`).
- Ensure newly created files inherit the shared group automatically via `setgid` (`2750`).
- Restrict file access to `640` (`-rw-r-----`) and prove with real commands that authorized reads succeed while unauthorized writes, directory listings, and external reads fail with permission denied errors.

## 2. Access Architecture Overview

```mermaid
flowchart TD
    group["Group: devops_lab (gid 1001)"]
    writer["app_writer (uid 1001, nologin)"] --> group
    reader["app_reader (uid 1002, nologin)"] --> group
    nobody["nobody (outside group)"]

    dir["/srv/rbac_lab<br/>app_writer:devops_lab | drwxr-s--- (2750)"]
    file["app.conf<br/>app_writer:devops_lab | -rw-r----- (640)"]
    dir --> file

    writer -- "Read / Write / Create" --> dir
    writer -- "Read / Write" --> file
    reader -- "Traverse & List (No Create)" --> dir
    reader -- "Read Only (No Append)" --> file
    nobody -- "Denied (List / Read)" --> dir
```

## 3. Environment Configuration

| Setting | Configuration |
| :--- | :--- |
| Operating system | Ubuntu Linux (VirtualBox local VM) |
| Hostname / admin user | `kernel` / `lgarcia` |
| Shared group | `devops_lab` (`gid 1001`) |
| Restricted accounts | `app_writer` (`uid 1001`), `app_reader` (`uid 1002`) — `-M -s /usr/sbin/nologin` |
| External test account | `nobody` (built-in unprivileged user outside `devops_lab`) |
| Shared workspace | `/srv/rbac_lab` (`2750` / `drwxr-s---`) |
| Sample config file | `/srv/rbac_lab/app.conf` (`640` / `-rw-r-----`) |
| Core commands practiced | `groupadd`, `useradd`, `mkdir -p`, `chown`, `chmod`, `getent group`, `id`, `ls -ld`, `ls -l`, `sudo -u`, `cat`, `touch` |

## 4. Implementation and Evidence

> All terminal screenshots were captured directly from the isolated local Ubuntu VM (`lgarcia@kernel`). Test users, the group, and `/srv/rbac_lab` were removed after evidence capture. No public IPs, passwords, or credentials appear in the screenshots.

### 4.1. Creating the group, non-login users, and shared workspace

I authenticated `sudo` beforehand, created the `devops_lab` group, added two restricted accounts with no home directory and `/usr/sbin/nologin`, created `/srv/rbac_lab`, assigned ownership to `app_writer:devops_lab`, and applied `2750` (`setgid` + group read/execute, no permissions for others).

```bash
sudo groupadd devops_lab
sudo useradd -M -s /usr/sbin/nologin -G devops_lab app_writer
sudo useradd -M -s /usr/sbin/nologin -G devops_lab app_reader
sudo mkdir -p /srv/rbac_lab
sudo chown app_writer:devops_lab /srv/rbac_lab
sudo chmod 2750 /srv/rbac_lab
getent group devops_lab
id app_writer
id app_reader
ls -ld /srv/rbac_lab
```

<details>
<summary>View users, group, and workspace setup evidence</summary>

![Group, restricted users, and /srv/rbac_lab directory configured with setgid 2750](screenshots/01-users-group-and-workspace.png)

</details>

### 4.2. Creating `app.conf` and tightening permissions to `640`

As `app_writer`, I created `/srv/rbac_lab/app.conf` and inspected its permissions immediately to verify automatic group inheritance (`devops_lab`) from the directory's `setgid` bit. I then tightened the file mode to `640` (`-rw-r-----`), appended a second line as `app_writer`, and verified the final permissions and file contents.

```bash
sudo -u app_writer bash -c 'echo "service=api-lab" > /srv/rbac_lab/app.conf'
sudo ls -l /srv/rbac_lab
sudo -u app_writer chmod 640 /srv/rbac_lab/app.conf
sudo -u app_writer bash -c 'echo "mode=least-privilege" >> /srv/rbac_lab/app.conf'
sudo ls -l /srv/rbac_lab
sudo -u app_writer cat /srv/rbac_lab/app.conf
```

<details>
<summary>View file creation and chmod 640 evidence</summary>

![app.conf inheriting devops_lab group and tightened to mode 640](screenshots/02-file-creation-and-permissions.png)

</details>

### 4.3. Authorized vs. denied access validation

I executed five checks across `app_reader` and `nobody` to confirm that read-only group access works while file creation, modification, directory listing, and external reads are all blocked.

```bash
sudo -u app_reader cat /srv/rbac_lab/app.conf
sudo -u app_reader touch /srv/rbac_lab/blocked.txt
sudo -u app_reader bash -c 'echo "change=denied" >> /srv/rbac_lab/app.conf'
sudo -u nobody ls /srv/rbac_lab
sudo -u nobody cat /srv/rbac_lab/app.conf
```

<details>
<summary>View access validation matrix evidence</summary>

![Authorized read by app_reader and denied write/list/read attempts by app_reader and nobody](screenshots/03-access-validation-matrix.png)

</details>

### 4.4. Environment cleanup

After validating and saving all screenshots, I removed the lab workspace and test accounts:

```bash
sudo rm -rf /srv/rbac_lab
sudo userdel app_reader
sudo userdel app_writer
sudo groupdel devops_lab
```

## 5. Access Control Matrix & Key Reference

| Principal | Role / Group | Action tested | Expected | Result |
| :--- | :--- | :--- | :--- | :--- |
| `app_writer` | Owner (`devops_lab`) | Create, `chmod 640`, append, read `app.conf` | Allowed | Allowed (`37` bytes written) |
| `app_reader` | Member (`devops_lab`) | Read `app.conf` (`cat`) | Allowed | Allowed |
| `app_reader` | Member (`devops_lab`) | Create `blocked.txt` (`touch`) | Denied | `Permission denied` |
| `app_reader` | Member (`devops_lab`) | Append to `app.conf` (`>>`) | Denied | `Permissão negada` |
| `nobody` | External user | List `/srv/rbac_lab` (`ls`) | Denied | `Permissão negada` |
| `nobody` | External user | Read `app.conf` (`cat`) | Denied | `Permission denied` |

**Permission breakdown:**

- **`2750` (`drwxr-s---`) on `/srv/rbac_lab`:** `2` sets `setgid` (new files inherit `devops_lab`), `7` grants owner `rwx`, `5` grants group `r-x` (traverse and list without write), and `0` blocks others completely.
- **`640` (`-rw-r-----`) on `app.conf`:** `6` grants owner `rw-`, `4` grants group `r--` (read only), and `0` blocks others.
- **`-M -s /usr/sbin/nologin`:** Creates dedicated service-style accounts with no home directory and no interactive shell login.

## 6. Cloud / AWS Context

This local lab mirrors core least-privilege concepts used daily in cloud and Linux server operations:

- **Service-account isolation:** Non-login accounts (`nologin`) reduce interactive attack surface, matching how background daemons and application processes run on Amazon EC2 instances.
- **Role-based boundaries (RBAC):** Separating writer ownership from read-only group access aligns directly with how AWS IAM groups and read-only vs. power-user policies avoid sharing elevated credentials.
- **Defense in depth:** Blocking `others` (`---`) at both the directory (`2750`) and file (`640`) layers ensures unauthorized processes cannot list directory entries or bypass parent checks to read configuration files directly.

## 7. Results and Conclusions

- `getent group devops_lab` returned `devops_lab:x:1001:app_writer,app_reader`, and `id` confirmed both accounts held secondary membership in `1001(devops_lab)` (`app_writer` `uid=1001`, `app_reader` `uid=1002`).
- `ls -ld /srv/rbac_lab` confirmed `drwxr-s--- 2 app_writer devops_lab 4096 Dec 25 05:11 /srv/rbac_lab`.
- Upon creation, `app.conf` automatically inherited group `devops_lab` (`-rw-r--r--`, `16` bytes) via `setgid`; after `chmod 640` and appending `mode=least-privilege`, it showed `-rw-r----- 1 app_writer devops_lab 37 Dec 25 05:13 app.conf`.
- Only `app_reader` succeeded in reading `app.conf` (`service=api-lab`, `mode=least-privilege`). Both write attempts by `app_reader` (`touch` and `>>`) and both directory/file access attempts by `nobody` (`ls` and `cat`) were denied as designed.
