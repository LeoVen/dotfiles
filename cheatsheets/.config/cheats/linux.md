# linux

---

## File types


| File type       | Cmd to crate       | `ls -l` |
| --------------- | ------------------ | ------- |
| Regular File    | touch              | `-`     |
| Directory       | mkdir              | `d`     |
| Block Files     | fdisk              | `b`     |
| Character Files | mknod              | `c`     |
| Pipe Files      | mkfifo             | `p`     |
| Symlink Files   | ln                 | `l`     |
| Socket Files    | `socket()` syscall | `s`     |

---

## chmod

| #   | Sum                | rwx | Permission              |
| --- | ------------------ | --- | ----------------------- |
| 7   | 4(r) + 2(w) + 1(x) | rwx | read, write and execute |
| 6   | 4(r) + 2(w)        | rw- | read and write          |
| 5   | 4(r)        + 1(x) | r-x | read and execute        |
| 4   | 4(r)               | r-- | read only               |
| 3   | 2(w) + 1(x)        | -wx | write and execute       |
| 2   | 2(w)               | -w- | write only              |
| 1   | 1(x)               | --x | execute only            |
| 0   | 0                  | --- | none                    |

MORE: `man chmod`

---

## Troubleshooting cheatsheet (systemd)

Commands for debugging a server running systemd.
Some tools are not installed by default:

```
sudo apt install sysstat htop iotop
```

### First 60 seconds

Quick triage to get the overall picture before digging deeper.

```
uptime                          # load average for 1, 5 and 15 min
systemctl --failed              # units that crashed
journalctl -p err -b            # errors since last boot
free -h                         # memory and swap
df -h                           # disk space
vmstat 1 5                      # cpu, memory, swap and io every second, 5 times
top                             # live processes
```

### Overall state

| Command                      | What it shows                                    |
| ---------------------------- | ------------------------------------------------ |
| `hostnamectl`                | Hostname, OS, kernel, virtualization             |
| `cat /etc/os-release`        | Distribution and version                         |
| `uname -r`                   | Kernel version                                   |
| `uptime`                     | Time since boot, logged in users, load average   |
| `systemctl status`           | Overall state (`running` or `degraded`) and tree |
| `systemctl --failed`         | Failed units                                     |
| `last -x reboot shutdown`    | Reboot and shutdown history                      |
| `who`                        | Who is logged in                                 |
| `dmesg -T --level=err,warn`  | Kernel errors and warnings with timestamps       |
| `systemd-analyze blame`      | Which units slowed down the boot                 |
| `systemd-analyze critical-chain` | Chain of units that blocked boot             |

### CPU

| Command                         | What it shows                                    |
| ------------------------------- | ------------------------------------------------ |
| `nproc`                         | Number of CPUs                                   |
| `lscpu`                         | CPU details                                      |
| `top` / `htop`                  | Live processes, press `P` to sort by CPU          |
| `mpstat -P ALL 1`               | Usage per CPU every second (sysstat)             |
| `pidstat 1`                     | Usage per process every second (sysstat)         |
| `systemd-cgtop`                 | CPU, memory and IO per systemd unit (cgroup)     |

Top 10 processes by CPU:

```
ps aux --sort=-%cpu | head -n 11
```

**Reading the numbers**

- Load average: compare it with `nproc`. With 1 CPU, a load of `1.0` means fully used, above that means processes are waiting.
- `us` - user space, `sy` - kernel, `id` - idle.
- `wa` - waiting for IO. High values mean the disk is the bottleneck, not the CPU.
- `st` - steal time. CPU taken by the hypervisor for other VMs. High values on a VPS mean a noisy neighbour, nothing to fix inside the server.

### Memory

| Command                          | What it shows                                   |
| -------------------------------- | ----------------------------------------------- |
| `free -h`                        | Memory and swap usage                           |
| `swapon --show`                  | Active swap files and partitions                |
| `cat /proc/meminfo`              | Detailed memory stats                           |
| `cat /proc/sys/vm/swappiness`    | How eagerly the kernel swaps (default 60)       |
| `vmstat 1 5`                     | `si`/`so` columns are swap in/out per second    |
| `top` / `htop`                   | Press `M` to sort by memory                     |
| `systemctl status <unit>`        | `Memory:` line shows usage of a service         |

Top 10 processes by memory:

```
ps aux --sort=-%mem | head -n 11
```

Check if the OOM killer terminated something:

```
journalctl -k -b | grep -i -e oom -e "out of memory"
```

**Reading the numbers**

- Look at `available` in `free -h`, not `free`. Linux uses spare memory as cache and frees it on demand.
- Constant non-zero `si`/`so` in `vmstat` means the system is swapping, i.e. it needs more memory.

### Disk

| Command                              | What it shows                                  |
| ------------------------------------ | ---------------------------------------------- |
| `df -h`                              | Space used per filesystem                      |
| `df -i`                              | Inodes used. Disk can be "full" with free space |
| `lsblk`                              | Disks, partitions and mount points             |
| `findmnt`                            | Mounted filesystems as a tree                  |
| `cat /etc/fstab`                     | Filesystems mounted at boot                    |
| `sudo mount -a`                      | Test `/etc/fstab` without rebooting            |
| `iostat -xz 1`                       | IO per disk, `%util` and `await` (sysstat)     |
| `sudo iotop -o`                      | Processes currently doing IO                   |
| `journalctl --disk-usage`            | Space used by the journal                      |
| `sudo journalctl --vacuum-size=200M` | Shrink the journal to 200M                     |
| `cat /sys/block/vda/queue/rotational` | `1` for HDD, `0` for SSD                      |

Biggest directories in the root filesystem:

```
sudo du -xh --max-depth=1 / | sort -h
```

Files bigger than 100M:

```
sudo find / -xdev -type f -size +100M -exec ls -lh {} \;
```

Deleted files still held open by a process (space is only freed after restarting it):

```
sudo lsof +L1
```

**Reading the numbers**

- `%util` near 100% in `iostat` means the disk is saturated.
- `await` is the average time in ms for a request. An HDD is much slower than an SSD here.

### Network

| Command                            | What it shows                              |
| ---------------------------------- | ------------------------------------------ |
| `ip a`                             | Interfaces and addresses                   |
| `ip r`                             | Routing table                              |
| `ss -tulpn`                        | Listening ports and the owning process     |
| `ss -s`                            | Socket summary                             |
| `sudo ufw status verbose`          | Firewall rules                             |
| `sudo fail2ban-client status sshd` | Banned IPs for SSH                         |

### Services (systemctl)

| Command                                         | What it does                              |
| ----------------------------------------------- | ----------------------------------------- |
| `systemctl status <unit>`                       | State, PID, memory and recent logs        |
| `sudo systemctl start/stop/restart <unit>`      | Control a service                         |
| `sudo systemctl reload <unit>`                  | Reload config without restarting          |
| `sudo systemctl enable --now <unit>`            | Start now and on boot                     |
| `systemctl is-active <unit>`                    | `active` or `inactive`                    |
| `systemctl is-enabled <unit>`                   | Starts on boot or not                     |
| `systemctl list-units --type=service --state=running` | Running services                    |
| `systemctl list-timers`                         | Scheduled timers (systemd version of cron) |
| `systemctl cat <unit>`                          | Show the unit file and overrides          |
| `sudo systemctl edit <unit>`                    | Create an override for the unit           |
| `sudo systemctl daemon-reload`                  | Reload unit files after changing them     |
| `sudo systemctl reset-failed`                   | Clear the failed state of units           |

### Logs (journalctl)

| Command                                  | What it shows                          |
| ---------------------------------------- | -------------------------------------- |
| `journalctl -u <unit>`                   | Logs of a unit                         |
| `journalctl -u <unit> -f`                | Follow logs live                       |
| `journalctl -u <unit> -n 100`            | Last 100 lines                         |
| `journalctl -e`                          | Jump to the end                        |
| `journalctl -b`                          | Logs since current boot                |
| `journalctl -b -1`                       | Logs of the previous boot (after crash) |
| `journalctl --list-boots`                | All recorded boots                     |
| `journalctl -p err`                      | Only errors and worse                  |
| `journalctl -k`                          | Kernel messages (like `dmesg`)         |
| `journalctl --since "1 hour ago"`        | Time filter, also `--until`            |
| `journalctl --since today -u ssh`        | SSH logins and attempts today          |

Priorities for `-p`: `emerg`, `alert`, `crit`, `err`, `warning`, `notice`, `info`, `debug`.

