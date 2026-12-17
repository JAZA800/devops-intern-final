[![CI](https://github.com/JAZA800/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/JAZA800/devops-intern-final/actions/workflows/ci.yml)

# DevOps Intern Final Assessment

**Author:** Jaza Saifi
**Submission date:** 2026-12-17

## Architecture

```
GitHub source -> GitHub Actions (lint, build, test, publish) -> GHCR
GHCR -> Nomad (Docker driver) <- health checks -- Consul
Nomad container logs -> Promtail -> Loki -> Grafana
```

## Prerequisites (versions used)

```
Docker version 29.10.1, build c48360f
Docker Compose version v5.8.1
Nomad v2.1.1
Consul v2.1.1
version: 0.11.0
```

## Quick Start

Needs curl and permission to run Docker. Ports 3000 and 3100 must be free.
Run each agent in its own terminal.

```bash
git clone https://github.com/JAZA800/devops-intern-final.git
cd devops-intern-final
consul agent -dev        # terminal 2
sudo nomad agent -dev    # terminal 3
nomad job run -var="image_tag=$(git rev-parse HEAD)" nomad/nginx-app.nomad.hcl
./scripts/healthcheck.sh "http://$(nomad alloc status -t '{{with index .AllocatedResources.Shared.Ports 0}}{{.HostIP}}:{{.Value}}{{end}}' $(nomad job allocs -t '{{with index . 0}}{{.ID}}{{end}}' nginx-app))"
docker compose -f monitoring/docker-compose.yaml up -d
```

## Task 1: Source control

Work was done on `feature/*` branches and merged into `main` through self-reviewed pull requests, using conventional commit messages. The final state is tagged `v1.0.0`.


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


## Task 4: Continuous integration

`.github/workflows/ci.yml` runs lint, build and test on pushes and pull requests to `main`. Pushes to `main` also publish the image to `ghcr.io/jaza800/devops-intern-final`, tagged with the commit SHA and `latest`.

![CI pipeline](docs/screenshots/ci-pipeline.png)

## Task 5: Nomad deployment

Start the agents in separate terminals: `consul agent -dev` and `sudo nomad agent -dev`.

```console
$ TAG=d390182616f4769be0748dd635fce2e368b1bc11
$ nomad job validate -var="image_tag=$TAG" nomad/nginx-app.nomad.hcl
Job Warnings:
1 warning:

* group "web" defines services, but neither the group nor any of its tasks have shutdown_delay set

Job validation successful
$ nomad job plan -var="image_tag=$TAG" nomad/nginx-app.nomad.hcl
Job: "nginx-app"
Task Group: "web" (1 ignore)
  Task: "nginx"

Scheduler dry-run:
- All tasks successfully allocated.

Job Warnings:
1 warning:

* group "web" defines services, but neither the group nor any of its tasks have shutdown_delay set

Job Modify Index: 11
To submit the job with version verification run:

nomad job run -check-index 11 -var="image_tag=d390182616f4769be0748dd635fce2e368b1bc11" nomad/nginx-app.nomad.hcl

When running the job with the check-index flag, the job will only be run if the
job modify index given matches the server-side version. If the index has
changed, another user has modified the job and the plan's results are
potentially invalid.
$ nomad job run -var="image_tag=$TAG" nomad/nginx-app.nomad.hcl
Job Warnings:
1 warning:

* group "web" defines services, but neither the group nor any of its tasks have shutdown_delay set

==> 2026-12-16T16:35:29+05:30: Monitoring evaluation "301a0264"
    2026-12-16T16:35:29+05:30: Evaluation triggered by job "nginx-app"
    2026-12-16T16:35:29+05:30: Evaluation within deployment: "93663404"
    2026-12-16T16:35:29+05:30: Evaluation status changed: "pending" -> "complete"
==> 2026-12-16T16:35:29+05:30: Evaluation "301a0264" finished with status "complete"
==> 2026-12-16T16:35:29+05:30: Monitoring deployment "93663404"
    
2026-12-16T16:35:29+05:30
ID          = 93663404
Job ID      = nginx-app
Job Version = 0
Status      = successful
Description = Deployment completed successfully

Deployed
Task Group  Auto Revert  Desired  Placed  Healthy  Unhealthy  Progress Deadline
web         true         1        1       1        0          2026-12-16T16:42:39+05:30
$ nomad job status nginx-app
ID            = nginx-app
Name          = nginx-app
Submit Date   = 2026-12-16T16:32:22+05:30
Type          = service
Priority      = 50
Datacenters   = dc1
Namespace     = default
Node Pool     = default
Status        = running
Periodic      = false
Parameterized = false

Summary
Task Group  Queued  Starting  Running  Failed  Complete  Lost  Unknown
web         0       0         1        0       0         0     0

Latest Deployment
ID          = 93663404
Status      = successful
Description = Deployment completed successfully

Deployed
Task Group  Auto Revert  Desired  Placed  Healthy  Unhealthy  Progress Deadline
web         true         1        1       1        0          2026-12-16T16:42:39+05:30

Allocations
ID        Node ID   Task Group  Version  Desired  Status   Created   Modified
274c53e4  38edf323  web         0        run      running  3m6s ago  2m49s ago
```

![Nomad job](docs/screenshots/nomad-job.png)

Consul health check:

```console
$ curl -s http://127.0.0.1:8500/v1/health/checks/nginx-app
[
    {
        "Node": "fedora",
        "CheckID": "_nomad-check-20ebe69f0a18f1c8f466924b29635811e162472de04cbef7fd302c24711e621d",
        "Name": "service: \"nginx-app\" check",
        "Status": "passing",
        "Notes": "",
        "Output": "HTTP GET http://127.0.0.1:30853/healthz: 200 OK Output: ok\n",
        "ServiceID": "_nomad-task-274c53e4-446e-b8cf-8b1a-ec2eb860bc20-group-web-nginx-app-http",
        "ServiceName": "nginx-app",
        "ServiceTags": [],
        "Type": "http",
        "Interval": "10s",
        "Timeout": "2s",
        "ExposedPort": 0,
        "Definition": {},
        "CreateIndex": 35,
        "ModifyIndex": 36
    }
]
```

## Task 6: Log aggregation

See [monitoring/loki_setup.md](monitoring/loki_setup.md).

![Grafana Explore](docs/screenshots/grafana-loki.png)

## Troubleshooting

- Health check returned 403: Jenkins was using port 8080. Fixed with `sudo systemctl stop jenkins`.
- `docker run` reported that the name `web` was already in use. Fixed with `docker rm -f web`.
- CI test job failed because `dash` on Ubuntu rejected `pipefail`. Fixed by running the scripts with Bash.

## Known limitations

- Consul and Nomad run in single-node dev mode without ACLs or TLS, and lose state on restart.
- The scripts run with Bash because `pipefail` failed under `dash`.
- The application files were written for this project, not forked from an existing repository.
- Grafana allows anonymous admin access, for local use only.
- Promtail is end-of-life; Grafana Alloy would replace it.
