# Inventory commands

All read-only. Nothing writes, restarts or reconfigures. Save raw output to
`evidence/<date>-<command>.txt`.

## Every host

```bash
sudo -n true                                   # does sudo work without a prompt? decide here
hostnamectl; uname -r; nproc; free -h; uptime
df -hT; lsblk
ip -br a; ip r
ss -tulpn                                      # netstat -tulpn on CentOS 7
which docker && docker ps -a --format '{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
docker images --format '{{.Repository}}:{{.Tag}}\t{{.Size}}'; docker volume ls
crontab -l
for u in $(cut -d: -f1 /etc/passwd); do echo "--- $u"; crontab -u "$u" -l 2>/dev/null; done
cat /etc/crontab; ls -l /etc/cron.d/ && cat /etc/cron.d/*
ls -l /etc/cron.{hourly,daily,weekly,monthly}/ /var/spool/cron* 2>/dev/null
systemctl list-timers --all
systemctl list-units --type=service --state=running
du -xh --max-depth=2 / 2>/dev/null | sort -rh | head -40
```

Posture, for the security section of the page:

```bash
getent passwd | awk -F: '$3>=1000'
grep -E '^(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication)' /etc/ssh/sshd_config
ls -l ~/.ssh/authorized_keys && cat ~/.ssh/authorized_keys      # dates vs last clean-up
last -F | head -40
iptables -S 2>/dev/null; firewall-cmd --list-all 2>/dev/null; ufw status 2>/dev/null
getenforce 2>/dev/null
ps aux | grep -iE '<backup, EDR and vulnerability agents>' | grep -v grep
rpm -qa --last 2>/dev/null | head -50 || dpkg -l | tail -n +6 | awk '{print $2, $3}'
```

## NFS server

```bash
# from anywhere on the network, no login needed
showmount -e <server-ip>
rpcinfo -p <server-ip>

# on the host
cat /etc/exports; ls /etc/exports.d/ 2>/dev/null && cat /etc/exports.d/*
sudo exportfs -v                               # the proof of the no_root_squash finding
cat /proc/fs/nfsd/versions                     # v3 or v4 — changes how you find clients
nfsstat -s
systemctl status nfs-server nfs-mountd rpcbind

# who mounts it
sudo cat /proc/fs/nfsd/clients/*/info          # v4, the reliable one
cat /var/lib/nfs/rmtab                         # v3, never cleaned, dirty but a candidate list
sudo ss -tnp state established '( sport = :2049 )'
```

`showmount -a` returns nothing on v4, and that nothing means nothing. Repeat the socket sample
hourly over 24–48 h.

## MariaDB / MySQL host

```sql
SELECT table_schema,
       ROUND(SUM(data_length+index_length)/1024/1024/1024,1) AS gb,
       MAX(update_time) AS last_write
FROM information_schema.tables GROUP BY table_schema ORDER BY gb DESC;

SELECT user, host FROM mysql.user;
SHOW GRANTS FOR 'someuser'@'somehost';         -- look for % wildcards
SHOW FULL PROCESSLIST;                         -- sample repeatedly, hours apart
```

`performance_schema`, `userstat` and the general log are usually off on these hosts, so clients can
only be identified by sampling live connections. Say so on the page.

```bash
sudo ss -tnp state established '( sport = :3306 )'    # 60s windows, repeated
```

**SELECT only. Never INSERT/UPDATE/DELETE/DDL without explicit approval.**

## Docker / Nomad host

```bash
docker ps -a; docker service ls 2>/dev/null; docker stack ls 2>/dev/null
for c in $(docker ps -q); do echo "--- $c"; docker inspect "$c" --format '{{json .Config.Env}}'; done
nomad job status 2>/dev/null; nomad node status 2>/dev/null
find / -name 'docker-compose*.y*ml' -not -path '*/.git/*' 2>/dev/null
```

Container env vars are where cross-host dependencies hide — a `DATABASE_URL` pointing at another
host is the clearest evidence there is.

## Finding dependents, from outside the host

```bash
gh search code --owner <org> '<host-ip>'
gh search code --owner <org> --filename fstab
```

And on every candidate host:

```bash
mount | grep -i nfs
grep -rn '<host-ip>' /etc /opt /srv /home /var/spool/cron 2>/dev/null
grep -i '<host-ip>' /etc/fstab
```

Candidates: take the list of hosts from whatever inventory exists, mark each yes / no /
unreachable, and put the unreachable ones on the page.

## Reading the installed packages

A package list answers "what was this machine *meant* to be" better than any document. Three
questions, in order:

```bash
dpkg -l | tail -n +6 | wc -l                   # total — context, not signal
apt-mark showmanual | sort                     # what a human chose to install
apt-cache rdepends --installed <pkg>           # why a given package is there
zgrep -h "<pkg>" /var/log/apt/history.log*     # when, and in what batch
```

**`apt-mark showmanual` is the useful list.** On a server it is often 30–50 lines against 800+
installed, and it reads as the machine's purpose statement. Everything else arrived as a
dependency.

**Interpret by bucket, not package by package:**

| Bucket | Example | What it tells you |
|---|---|---|
| **The purpose** | `nfs-kernel-server` | Usually one or two packages. If you cannot name them, you have not understood the host |
| **Base metapackages** | `ubuntu-server`, `ubuntu-minimal`, `ubuntu-standard`, `linux-generic` | Pull in hundreds of packages nobody chose. **Check here before calling anything suspicious** |
| **Platform** | `open-vm-tools`, `cloud-init`, `cloud-utils` | Provisioning. Tells you how the VM was built |
| **Agents** | EDR, vulnerability scanner, `zabbix-agent2` | Security and monitoring. Note which are *absent* — that is the finding |
| **Operator tools** | `htop`, `net-tools`, `zip` | Someone worked here by hand |
| **Leftovers** | `zabbix-agent2-plugin-{mongodb,mssql,postgresql}` on a host with no database | Template drift — provisioned from a profile, never trimmed |

**Check `/etc/sudoers` itself, not just the group and `sudoers.d`.** An account can be outside
the `sudo` group, have no file in `/etc/sudoers.d/`, and still have `sudo` — because of
`%admin ALL=(ALL) ALL`, a legacy line from before Ubuntu 12.04 that survives every upgrade. An
access review that checks the two obvious places concludes the account has no privilege.
Distinguish the two refusals: `user is not in the sudoers file` means no authorisation;
**`a password is required` means there is authorisation** and you are reading the wrong file.

**Before writing "X is installed, why?" in a report, run `apt-cache rdepends --installed X`.**
`git`, for example, can look like a finding and be only a dependency of `ubuntu-server` that came
with the base install. Confirm non-use separately: no `/etc/gitconfig`, no `~/.gitconfig`, no
`.git` directories on disk, nothing in `.bash_history`. "Present but unused" is a different claim
from "someone put it here", and only the second is interesting.

**What is missing matters as much as what is there.** Software installed outside `apt` will not
appear: vendor agents (backup, log shipping) can run as systemd units and be absent from
`dpkg`. Cross-check:

```bash
ls -la /etc/systemd/system/*.service            # units nobody packaged
ls /opt /usr/local                              # vendor installers land here
snap list                                       # a whole second package system
ps aux --sort=-%mem | head -30                  # what actually runs
```

`snap` is the one people forget: a server can carry `lxd` snaps and the systemd units to start
them with no container running.

**Worth saying in the record:** when the security and observability agents are the largest
consumers of memory on the host. That is a sizing input for the migration target, not a
complaint.

## Finding who depends on a host — what actually works

For a file server (NFS). The methods people reach for first are the ones that lie.

### The methods that give false answers

| Method | What it returns | Why it lies |
|---|---|---|
| An inventory spreadsheet of "Listening Ports" | Nothing useful | A listening port is a **server** property. **A client of anything listens on nothing.** Structurally cannot answer the question |
| `rpcbind` + port 111 in an inventory | Many candidate hosts | That is the server side of RPC. Most of them may mount nothing |
| `showmount -a <server>` | Empty | NFSv4 does not go through `mountd` |
| `/var/lib/nfs/rmtab` | Empty, or years of stale entries | Same reason, plus it is never cleaned |
| `grep <server-ip> /etc/fstab` on clients | **Empty — and that proves nothing** | Docker mounts NFS volumes through `driver_opts`, not through the system's `fstab`. Looking in the wrong place returns a clean negative that reads like evidence |

### The methods that work

**On the server**, as root:

```bash
cat /proc/fs/nfsd/clients/*/info      # NFSv4 — clients name themselves
cat /proc/fs/nfsd/versions            # which versions are even enabled
ss -tn state established '( sport = :2049 )'
```

`/proc/fs/nfsd/clients/` is the one that ends the argument: each session carries the client's
own hostname and kernel version, straight from the protocol. No inference.

Expect **more sessions than hosts** — one per client *per NFS version*. A host that mounts some
volumes at `vers=4.0` and the root at `4.2` counts twice. That asymmetry is itself a finding:
mounts made at different times, never cleaned up.

**On each client:**

```bash
mount | grep <server-ip>                      # the truth, including Docker's ephemeral mounts
docker volume inspect $(docker volume ls -q)  # how each volume is declared
docker service ls                             # what breaks if the server goes
docker service ps <service> --no-trunc        # why a stopped service stopped
```

That last one earns its own note below.

**In the files themselves.** On a Swarm estate the compose files declare the mount:

```yaml
volumes:
  <volume>:
    driver_opts:
      type: "nfs"
      o: "nfsvers=4,addr=<server-ip>"
      device: ":/<export>/<volume>/"
```

Grep the stack definitions for the server's IP and you get the full map without touching a
client. Those files may live on the share itself.

### `docker service ps` — read why things stopped

A service sitting at `0/0` looks like a decision. It may be a failure nobody noticed:

```
<stack>_<service>.1   Rejected 11 months ago
  "mount :/<export>/<volume>, nfsvers=4,addr=<server-ip>: no route to host"
```

That is what a reboot of the NFS server leaves behind. Swarm retries a few times, marks
`Rejected`, and never tries again — **for those tasks**.

**Read the whole task list before concluding the service was down.** Another task may have kept
running, or the service may have moved elsewhere.

**Check the task history of every stopped service before writing "retired" or "unused" in a
record.** It takes one command, and it can change the conclusion of an entire ticket.

### Last use — measure it, per artefact type

`is-active` is not `is-used`. Every row below answers *when was this last used*; the record gets
the answer **and the command**, or the words `use not determined`.

| Artefact | Command | What it actually proves |
|---|---|---|
| systemd unit | `systemctl show -p ActiveEnterTimestamp,ExecMainStartTimestamp <unit>` | Since when it runs. **Not** that it does anything |
| Listening port | `ss -tnp state established '( sport = :N )'`, repeated hours apart, plus the service's own log | Someone connects. A single sample misses the periodic |
| Firewall rule | Cross `ufw status numbered` against `ss -tulpn` | A rule for a port where nothing listens is residual |
| apt package | `apt-cache rdepends --installed X` first, then `dpkg -L X \| xargs -r stat -c '%x %n'` | Whether it came as a dependency; whether its files were ever read. **`atime` is worthless under `noatime`/`relatime` — check the mount options before concluding** |
| Snap | `snap list` + the thing it manages (`lxc list` for `lxd`) | Installed with nothing inside |
| Container | `docker inspect -f '{{.State.StartedAt}} {{.Created}}'` | Since when it runs, and who created it (`com.hashicorp.nomad.alloc_id` and friends) |
| Image | `docker ps -a --filter ancestor=<image>` | `image ls` gives creation, never use |
| Self-hosted runner | `ls -lt ~/actions-runner/_diag/Worker_*.log \| head` | **The date of the last job. It is the only place it exists** — the unit says `active` regardless |
| Authorized SSH key | `grep 'Accepted publickey' /var/log/auth.log*` — the default `LogLevel INFO` already prints the **accepted** key's fingerprint; match it against `ssh-keygen -lf authorized_keys` | Per key, **bounded by auth.log retention** (say the window). `LogLevel VERBOSE` is only needed for keys that were *offered and refused*. Never change the LogLevel to find out — that is a write |
| Account | `lastlog`, `last -F <user>` | Last interactive login. Misses cron, sudo and service use |
| Mount | `mount` vs `/etc/fstab`; `/proc/self/mountstats` for NFS | Declared ≠ mounted; and whether any I/O ever crossed it |
| Network interface | `ip -s link show <if>` | RX/TX counters since boot. Zero on a 348-day uptime is an answer |
| Cron job | The job's own log, plus `grep CRON /var/log/syslog` | That it fired. Not that it produced anything — cross with the output it should write |
| Data file | `stat` | `mtime` is a write, not a training, a copy or a run. Say which you measured |
| Table | `SHOW TABLE STATUS` `Update_time`, or the newest row's timestamp | Freshness against the expected cadence |

**Record the window with the answer.** "No manual installs in the apt history" is only true *for
the retained period*; "nothing connected" is only true *for the samples taken*.

### Mount options decide the blast radius

Read them, and put them in the record:

| Option | What it means at cutover |
|---|---|
| **`hard`** (the default) | A server outage **blocks** processes instead of failing them. No error, no alarm — an `ls` hangs forever. Combined with Swarm's `Rejected`, an outage is permanent until someone restarts each service by hand |
| `soft` | Fails with an error. Worse for data integrity, better for visibility |
| `acregmin`/`acregmax` | Attribute cache. 1800 means a write on one host is invisible to another for 30 minutes |
| `sec=sys` | **No authentication.** The client declares its uid and the server believes it. This is what makes `no_root_squash` serious |

A shared storage host with `hard` mounts and no automatic recovery is a migration requirement,
not an operational footnote.

### A database on NFS

If a `PGDATA` or MySQL datadir sits on an NFS volume, say so explicitly. `fsync` and locking over NFS do not give the guarantees the
engine assumes, and with `hard` a storage failure hangs the database rather than failing it.

## Limits to respect

- **Metadata, not content.** Names, sizes, dates, uid/gid. Do not open files inside exports or
  web roots — they may hold personal data and, after an incident, quarantined malware.
- **`du` and `find` over hundreds of GB cost real I/O** on a production host with unknown
  consumers. `nice -n 19 ionice -c3`, bounded `--max-depth`, and ask first.
- **Nothing that writes.** No `exportfs -ra`, no `systemctl`, no edits, no package installs.

## DB hosts: reaching SQL read-only

- **SSH password ≠ MySQL `root` password.** An SSH account with `sudo (ALL) ALL` does not give
  `root@localhost`: it needs its own password unless there is a `/root/.my.cnf`.
- **App accounts are often host-restricted.** `Access denied for '<user>'@'127.0.0.1'` can mean
  the account is granted only from the host where the app runs. Read from there, or ask for a
  dedicated RO account.
- Reader credentials: the secret manager (`credentials.md`, in this folder).
- Password on stdin, never argv: `mysql --defaults-extra-file=/dev/stdin -u <user>`. A `user=`
  line in that stdin file may be ignored (falls back to the login user) — pass `-u` explicitly.
- **SSH may lock the account after a few failed logins** — never loop over usernames. With no
  `mysql` client on the host, use a container:
  `docker run --rm -i --network host mariadb:10.11 mariadb …`.
- A `GROUP BY` over hundreds of millions of rows can take many minutes. Loose index scans
  (`MIN/MAX … GROUP BY <indexed column>`) take seconds — start there.

## Access, history, logs and sampling (commands)

```bash
pgrep -fl -i <vpn-client>                                    # is the VPN client running (never run its binary)
ssh -o BatchMode=yes <user>@<host> 'hostname; date -u'  # must print the host name
ls -la /var/lib/docker/containers/*/*-json.log               # size of a container log before reading it
nice -n 19 ionice -c3 tail -c 5000000 <log> | grep -a <text> # big logs: tail/head/grep, never `docker logs`
docker inspect -f '{{.LogPath}}' <container>                 # log of an agent that launches containers
docker image ls                                              # an image with no container hints at launched work
ss -tn state syn-sent; cat /proc/net/nf_conntrack            # attempts that never connected (if conntrack exists)
grep -oiE '(FROM|JOIN|INTO|UPDATE|DELETE FROM)[[:space:]]+[A-Za-z_][A-Za-z0-9_.]*' <file>   # table names from code
```

Connection sampling (only for what no log keeps): one background SSH session, a loop that reads the
connections every 2 minutes for 24 h; local filters take `--line-buffered`. The sample sees only
connections open at that instant.

Histories to read before sampling: `xferlog` (FTP), `secure` / `auth.log` (SSH, SFTP), web service logs,
each program's own log, `auditd` if it has `execve` rules. Note the window each one covers.
