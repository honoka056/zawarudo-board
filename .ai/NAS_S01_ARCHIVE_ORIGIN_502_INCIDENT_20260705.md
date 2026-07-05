# NAS-S01 Archive Origin 502 Incident

Status: RESOLVED
Date: 2026-07-05
Scope: `/virtuelles/archive/src/` public archive media serving through NAS
origin.

## Summary

Archive HTML under `/virtuelles/archive/res/` was reachable, but archive media
under `/virtuelles/archive/src/` returned HTTP 502.

Example reported URLs:

```text
https://majeur.zawarudo.org/virtuelles/archive/res/1619070.html
https://majeur.zawarudo.org/virtuelles/archive/src/1720705788942.png
```

The HTML path was unaffected because it is served from the local VPS archive
tree. The media path was affected because NAS-S01 forces
`/virtuelles/archive/src/` through the NAS archive-origin proxy.

## Impact

Affected:

```text
https://majeur.zawarudo.org/virtuelles/archive/src/*
```

Observed behavior:

```text
public archive media: HTTP 502
public archive HTML: HTTP 200
```

No evidence of archive media data loss was found during this incident. The
failure was in the NAS-origin serving layer.

## Root Cause

The VPS nginx configuration was still correctly proxying archive media to:

```text
http://100.64.141.13:8080
```

But the NAS host was not providing the expected archive-origin service on
`100.64.141.13:8080`.

Initial checks showed:

```text
curl http://100.64.141.13:8080/...
  -> connection refused

NAS ss -ltnp
  -> no listener on 100.64.141.13:8080

docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml ps
  -> no running archive-origin service
```

After starting the existing compose service, the container was running but did
not expose the expected port mapping. The existing container therefore had to
be recreated so Docker would apply the compose port binding.

## Fix Applied

On the NAS host, using the existing compose file:

```text
/srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml
```

The archive-origin stack was recreated:

```bash
docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml up -d --force-recreate
```

This restored the expected binding:

```text
archive-origin   nginx:1.28   Up   100.64.141.13:8080->80/tcp
```

No VPS nginx change was made.
No archive PHP change was made.
No archive media file was changed or deleted.
No NAS media file was changed or deleted.

## Verification

After recreation, the reported media URL returned successfully:

```text
https://majeur.zawarudo.org/virtuelles/archive/src/1720705788942.png
HTTP/2 200
x-archive-origin: nas
content-type: image/png
```

NAS direct origin checks passed:

```text
http://100.64.141.13:8080/healthz
  HTTP/1.1 200

http://100.64.141.13:8080/virtuelles/archive/src/1580575318418.jpg
  HTTP/1.1 200

http://100.64.141.13:8080/virtuelles/archive/src/1581751908869.mp4
  HTTP/1.1 206 with Range: bytes=0-1023

http://100.64.141.13:8080/virtuelles/archive/src/__nas_s01_missing_probe_20260704.bin
  HTTP/1.1 404
```

Public path checks passed:

```text
archive image: HTTP 200, x-archive-origin: nas
archive MP4 range: HTTP 206, x-archive-origin: nas
missing archive media: HTTP 404, x-archive-origin: nas
```

## Current State

NAS archive-origin is running and listening on:

```text
100.64.141.13:8080
```

Production archive media serving through NAS-S01 is restored.

## Follow-Up Recommendation

Add a NAS-side boot/health guard for the archive-origin compose stack.

Minimum useful checks:

```text
docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml ps
ss -ltn | grep '100.64.141.13:8080'
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

The guard should alert or restart the compose stack if the container is absent,
running without the expected port binding, or failing `/healthz`.

## Current Active Patch

None.
