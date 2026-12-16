[![CI](https://github.com/JAZA800/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/JAZA800/devops-intern-final/actions/workflows/ci.yml)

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

## Task 3: Containerisation

```bash
docker build --build-arg BUILD_SHA=$(git rev-parse --short HEAD) -t devops-nginx:local app/
docker run -d --name web -p 8080:8080 devops-nginx:local
```

```console
$ docker images devops-nginx
IMAGE                ID             DISK USAGE   CONTENT SIZE   EXTRA
devops-nginx:local   30263e9c9f9b       20.1MB         5.45MB   U    
$ curl -i http://localhost:8080/
HTTP/1.1 200 OK
Server: nginx/1.27.5
Date: Wed, 16 Dec 2026 10:42:09 GMT
Content-Type: text/html
Content-Length: 255
Last-Modified: Wed, 16 Dec 2026 10:37:37 GMT
Connection: keep-alive
ETag: "6b2269f1-ff"
Accept-Ranges: bytes

<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>DevOps Intern Final</title></head>
<body>
  <h1>DevOps Intern Final Assessment</h1>
  <p>Name: Jaza Saifi</p>
  <p>Assessment date: 2026-12-16</p>
  <p>Build: fbd166a</p>
</body>
</html>
$ curl -i http://localhost:8080/healthz
HTTP/1.1 200 OK
Server: nginx/1.27.5
Date: Wed, 16 Dec 2026 10:42:09 GMT
Content-Type: text/plain
Content-Length: 3
Connection: keep-alive

ok
$ ./scripts/healthcheck.sh
OK: http://localhost:8080 returned HTTP 200
```

## Troubleshooting

- Health check returned 403: Jenkins was using port 8080. Fixed with `sudo systemctl stop jenkins`.
- `docker run` reported that the name `web` was already in use. Fixed with `docker rm -f web`.
- CI test job failed because `dash` on Ubuntu rejected `pipefail`. Fixed by running the scripts with Bash.
