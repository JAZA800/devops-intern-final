# Loki setup

## Start
With Consul, Nomad and the nginx-app job running:

    docker compose -f monitoring/docker-compose.yaml up -d

Grafana: http://127.0.0.1:3000 (Explore, Loki data source)

## Labels
`job`, `service`, `container`, `nomad_alloc_id`

## Queries and results
All logs for a missing page:

    {job="nginx"} |= "missing-page"

Result (access log; the matching error log was returned too):

    "GET /missing-page HTTP/1.1" 404 153 "-" "curl/8.18.0"

Access logs with 4xx or 5xx status:

    {job="nginx"} | pattern `<_> "<method> <path> <_>" <status> <_>` | status =~ "[45].."

![Grafana Explore](../docs/screenshots/grafana-loki.png)

## Problems and fixes
- Filtering on `status != "200"` also returned startup messages. Fixed by matching `[45]..` only.

## Limitations
- Promtail is end-of-life; Grafana Alloy is its replacement.
- Anonymous Grafana admin access is for local use only.
- Promtail has access to the Docker socket, with SELinux labelling disabled.
- Logs are not kept in a named volume.
