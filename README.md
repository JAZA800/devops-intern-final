# DevOps Intern Final Assessment

## Task 2: Linux scripting

```console
$ ./scripts/sysinfo.sh
User: jaza (effective UID: 1000)
Hostname: fedora
Kernel: 7.3.8-200.fc44.x86_64
Date: 2026-12-16T10:29:24Z
--- Disk usage ---
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme0n1p3  952G  155G  781G  17% /
devtmpfs        4.0M     0  4.0M   0% /dev
tmpfs            16G   92K   16G   1% /dev/shm
efivarfs        128K   68K   56K  55% /sys/firmware/efi/efivars
tmpfs           6.1G  2.6M  6.1G   1% /run
none            1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
none            1.0M     0  1.0M   0% /run/credentials/systemd-resolved.service
tmpfs            16G   57M   16G   1% /tmp
/dev/nvme0n1p3  952G  155G  781G  17% /home
/dev/nvme0n1p2  2.0G  908M  920M  50% /boot
/dev/nvme0n1p1  599M   46M  554M   8% /boot/efi
tmpfs           3.1G  148K  3.1G   1% /run/user/1000
--- Memory usage ---
               total        used        free      shared  buff/cache   available
Mem:            30Gi       6.7Gi        15Gi        88Mi       9.3Gi        23Gi
Swap:          8.0Gi          0B       8.0Gi
--- Docker daemon ---
Running
$ ./scripts/healthcheck.sh
FAIL: http://localhost:8080 returned HTTP 000 (expected 200)
```
