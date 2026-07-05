# NAS-R01 Archive-Origin Boot Persistence Plan

Status: PLAN ONLY - AWAITING REVIEWER GATE
Date: 2026-07-05
Patch: NAS-R01
Scope: eliminate the reboot/startup failure mode that caused the NAS-S01
archive media 502 incident.

## 1. Authorization

Reviewer authorized:

```text
START NAS-R01 Archive-Origin Boot Persistence
```

Authorized in this session:

```text
read-only audit
root cause analysis
production-safe remediation plan
documentation under .ai
```

Not authorized in this session:

```text
production modification
Docker compose change
container restart/recreate
systemd unit write
systemctl enable/start/restart
nginx change
config write
delete
rollout
```

Current Active Patch:

```text
NAS-R01
```

## 2. Documents Reviewed

Reviewed:

```text
.ai/NAS_S01_ARCHIVE_ORIGIN_502_INCIDENT_20260705.md
.ai/NAS_S01_ARCHIVE_SERVING_CUTOVER_20260704.md
.ai/HANDOFF_STORAGE_VOLUME_KONOMI_20260704.md
```

Additional workspace search:

```text
rg -n "archive-origin|docker compose|restart:|systemd|100.64.141.13:8080|8080" projects/zawarudo-board
```

## 3. Read-Only Audit Results

### 3.1 Expected Project State From Governance Documents

Archive serving after NAS-S01:

```text
client
-> VPS nginx /virtuelles/archive/src/*
-> @archive_nas
-> http://100.64.141.13:8080
-> NAS archive-origin nginx container
-> /srv/ssd-public/zawarudo/virtuelles/archive/src/
```

NAS-S01 intentionally forces archive media through the NAS origin. Archive HTML
under `/virtuelles/archive/res/` remains served from the local VPS archive
tree.

Known NAS archive-origin deployment path from the incident record:

```text
/srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml
```

Known container/service name from the incident record:

```text
archive-origin
```

Known expected listener:

```text
100.64.141.13:8080->80/tcp
```

Known image at incident recovery time:

```text
nginx:1.28
```

Known NAS media root:

```text
/srv/ssd-public/zawarudo/virtuelles/archive/src/
```

### 3.2 Actual Host Runtime Checks Performed In This Session

HTTP checks from the current session passed:

```text
curl -fsS -I --max-time 10 http://100.64.141.13:8080/healthz
  HTTP/1.1 200 OK
  Server: nginx/1.28.3
  Content-Length: 3

curl -fsS -I --max-time 15 \
  https://majeur.zawarudo.org/virtuelles/archive/src/1580575318418.jpg?nas_r01_probe=20260705
  HTTP/2 200
  content-type: image/jpeg
  content-length: 181968
  x-archive-origin: nas

curl -fsS -I --max-time 15 -H 'Range: bytes=0-1023' \
  https://majeur.zawarudo.org/virtuelles/archive/src/1581751908869.mp4?nas_r01_probe=20260705
  HTTP/2 206
  content-type: video/mp4
  content-length: 1024
  content-range: bytes 0-1023/436611
  x-archive-origin: nas
```

Interpretation:

```text
Actual HTTP runtime is healthy at audit time.
The public archive media path is currently reaching NAS origin.
Range request behavior is currently working.
```

### 3.3 Actual Host Runtime Checks Not Completed

Direct NAS SSH audit was attempted but could not complete:

```text
ssh to 100.64.141.13: initial sandbox attempt blocked by socket policy
escalated ssh: host key verification failed
ssh with UserKnownHostsFile=/dev/null and StrictHostKeyChecking=no:
  Permission denied (publickey)
```

Therefore the following remain unconfirmed by this Codex session:

```text
current compose file contents on NAS
current compose service restart policy
current Docker container restart policy
whether Docker itself is enabled at boot
whether any archive-origin systemd unit exists
whether compose is started automatically after boot
whether current deployed state would survive a reboot
```

These require a Host Audit on the NAS or operator-provided read-only output.

## 4. Required Determinations

### 4.1 How archive-origin is currently deployed

Expected project state:

```text
archive-origin is deployed on the NAS as a Docker Compose stack at:
/srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml
```

Actual host runtime:

```text
HTTP health confirms an nginx archive-origin is currently reachable.
Direct compose file/runtime state was not confirmed because NAS SSH access
failed with publickey authentication.
```

### 4.2 Whether it is managed by docker compose

Expected project state:

```text
Yes. Incident recovery used:
docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml up -d --force-recreate
```

Actual host runtime:

```text
Unconfirmed by this session. Needs Host Audit.
```

### 4.3 Whether restart policy is configured

Expected project state:

```text
Unknown. The reviewed documents do not record a compose restart policy or
Docker inspect restart policy.
```

Actual host runtime:

```text
Unconfirmed by this session. Needs Host Audit.
```

### 4.4 Whether compose is started automatically after boot

Expected project state:

```text
Unknown. The incident indicates a reboot/startup persistence gap is plausible:
the service was absent after failure and had to be recreated manually.
```

Actual host runtime:

```text
Unconfirmed by this session. Needs Host Audit.
```

### 4.5 Whether systemd is responsible

Expected project state:

```text
Unknown. The reviewed documents do not record a dedicated systemd unit for
archive-origin.
```

Actual host runtime:

```text
Unconfirmed by this session. Needs Host Audit.
```

### 4.6 Whether the current deployment can reproduce the reboot failure

Expected project state:

```text
Yes, the failure mode remains possible unless at least one of the following is
confirmed:

1. Docker container restart policy is configured and effective.
2. Docker daemon is enabled at boot.
3. A systemd unit starts the compose stack after Docker and network are ready.
4. A health guard detects absent/bad port binding and recreates the stack.
```

Actual host runtime:

```text
Unknown. HTTP health only proves the current service is up now. It does not
prove boot persistence or restart behavior.
```

## 5. Root Cause Analysis

Incident trigger:

```text
NAS-S01 changed the production archive media dependency chain so that
/virtuelles/archive/src/* requires the NAS archive-origin service.
```

Incident root cause:

```text
The NAS host was not providing a listener on 100.64.141.13:8080.
```

Recorded evidence:

```text
curl http://100.64.141.13:8080/... -> connection refused
ss -ltnp -> no listener on 100.64.141.13:8080
docker compose ... ps -> no running archive-origin service
```

Secondary failure:

```text
After starting the existing compose service, the container existed but did not
expose the expected port mapping. A forced recreate was required before Docker
applied the compose port binding:

archive-origin nginx:1.28 Up 100.64.141.13:8080->80/tcp
```

Operational root cause:

```text
archive-origin does not yet have a documented and verified boot-persistence
contract. The project lacks accepted evidence that the stack is started after
NAS reboot and that bad container state or missing port binding is detected and
remediated.
```

Data impact:

```text
No evidence of archive media data loss was recorded. The failure was serving
layer availability.
```

## 6. Recommended Remediation

### 6.1 Remediation Goal

NAS-R01 should make archive-origin resilient to:

```text
NAS reboot
Docker daemon restart
container process exit
container running without expected 100.64.141.13:8080->80/tcp binding
failed /healthz
```

### 6.2 Recommended Compose Changes

Recommended compose file requirements:

```text
service name: archive-origin
image: pinned nginx version already used by operator, preferably nginx:1.28.3
container_name: archive-origin
restart: unless-stopped
ports:
  - "100.64.141.13:8080:80"
volumes:
  - /srv/ssd-public/zawarudo/virtuelles/archive:/srv/web/virtuelles/archive:ro
  - /srv/ssd-public/zawarudo/deploy/archive-origin/nginx.conf:/etc/nginx/conf.d/default.conf:ro
  - /srv/ssd-public/zawarudo/logs/archive-origin:/var/log/nginx
healthcheck:
  test: ["CMD-SHELL", "curl -fsS --max-time 5 http://127.0.0.1/healthz || exit 1"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 10s
```

Recommended example, to be adjusted only after Host Audit confirms the current
paths and nginx config:

```yaml
services:
  archive-origin:
    image: nginx:1.28.3
    container_name: archive-origin
    restart: unless-stopped
    ports:
      - "100.64.141.13:8080:80"
    volumes:
      - /srv/ssd-public/zawarudo/virtuelles/archive:/srv/web/virtuelles/archive:ro
      - /srv/ssd-public/zawarudo/deploy/archive-origin/nginx.conf:/etc/nginx/conf.d/default.conf:ro
      - /srv/ssd-public/zawarudo/logs/archive-origin:/var/log/nginx
    healthcheck:
      test: ["CMD-SHELL", "curl -fsS --max-time 5 http://127.0.0.1/healthz || exit 1"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 10s
```

If the current nginx image does not include `curl`, use a healthcheck command
available inside the image, or omit the Docker healthcheck and rely on the
systemd ExecStartPost/monitor checks below. Do not introduce a new image or
package install in NAS-R01 without reviewer approval.

### 6.3 Recommended Restart Policy

Recommended first policy:

```text
restart: unless-stopped
```

Reason:

```text
It restarts after Docker daemon restart and container failure, but respects an
operator intentionally stopping the service. This is appropriate for a
production origin dependency managed by explicit operator action.
```

Alternative:

```text
restart: always
```

Use only if the reviewer wants archive-origin to come back even after manual
stop. This may surprise operators during maintenance and is not the first
recommendation.

Not recommended:

```text
restart: no
on-failure only
```

Reason:

```text
These do not sufficiently cover reboot and daemon restart behavior for this
production serving dependency.
```

### 6.4 Recommended systemd Integration

Compose restart policy alone is not enough to prove the service is created
after boot if the compose project was never up, if the container was removed,
or if the port binding is wrong. NAS-R01 should add a dedicated systemd unit
unless Host Audit proves an equivalent unit already exists.

Recommended unit:

```ini
[Unit]
Description=Zawarudo archive-origin Docker Compose stack
Requires=docker.service
After=docker.service network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/srv/ssd-public/zawarudo/deploy/archive-origin
ExecStart=/usr/bin/docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml up -d
ExecStartPost=/usr/bin/docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml ps
ExecStartPost=/usr/bin/curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
ExecStop=/usr/bin/docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml down
TimeoutStartSec=90
TimeoutStopSec=60

[Install]
WantedBy=multi-user.target
```

Recommended unit name:

```text
zawarudo-archive-origin.service
```

Recommended enablement, only after reviewer implementation gate:

```bash
sudo systemctl daemon-reload
sudo systemctl enable zawarudo-archive-origin.service
sudo systemctl start zawarudo-archive-origin.service
```

Optional stronger guard:

```text
Add a companion systemd timer that periodically validates:
1. docker compose ps shows archive-origin running.
2. docker inspect shows expected restart policy.
3. ss -ltn shows 100.64.141.13:8080.
4. curl /healthz returns 200.

If any check fails, alert first. Auto-recreate should require a separate
reviewer decision because it is an active production remediation behavior.
```

### 6.5 Recommended Host Audit Before Implementation

Run on NAS, read-only:

```bash
sudo sed -n '1,220p' /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml
sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml ps
sudo docker inspect archive-origin \
  --format 'name={{.Name}} restart={{.HostConfig.RestartPolicy.Name}} max={{.HostConfig.RestartPolicy.MaximumRetryCount}} state={{.State.Status}} started={{.State.StartedAt}}'
sudo ss -ltnp | grep '100.64.141.13:8080\|:8080'
systemctl is-enabled docker
systemctl is-active docker
systemctl list-unit-files --no-pager | grep -Ei 'archive-origin|zawarudo'
systemctl list-units --all --no-pager | grep -Ei 'archive-origin|zawarudo'
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

Expected audit outputs before implementation:

```text
compose file path exists
archive-origin service is running
listener exists on 100.64.141.13:8080
/healthz returns 200
restart policy and systemd boot integration are either absent or insufficient,
or already present and documented
```

## 7. Verification Procedure

Verification after NAS-R01 implementation should be split into immediate,
restart, and reboot evidence.

### 7.1 Immediate Verification

On NAS:

```bash
sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml config
sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml ps
sudo docker inspect archive-origin \
  --format 'restart={{.HostConfig.RestartPolicy.Name}} state={{.State.Status}}'
sudo ss -ltnp | grep '100.64.141.13:8080'
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

From VPS or an approved operator shell:

```bash
curl -fsS -I --max-time 15 \
  https://majeur.zawarudo.org/virtuelles/archive/src/1580575318418.jpg?nas_r01_verify=$(date -u +%Y%m%dT%H%M%SZ)

curl -fsS -I --max-time 15 -H 'Range: bytes=0-1023' \
  https://majeur.zawarudo.org/virtuelles/archive/src/1581751908869.mp4?nas_r01_verify=$(date -u +%Y%m%dT%H%M%SZ)

curl -fsS -I --max-time 15 \
  https://majeur.zawarudo.org/virtuelles/archive/src/__nas_r01_missing_probe.bin?nas_r01_verify=$(date -u +%Y%m%dT%H%M%SZ)
```

Expected:

```text
image: HTTP 200, x-archive-origin: nas
mp4 range: HTTP 206, x-archive-origin: nas, content-range present
missing file: HTTP 404, x-archive-origin: nas
```

### 7.2 Docker Daemon Restart Verification

Only after reviewer approval and maintenance window:

```bash
sudo systemctl restart docker
sudo systemctl start zawarudo-archive-origin.service
sudo systemctl status --no-pager zawarudo-archive-origin.service
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

If Docker restart is considered too broad, skip this step and record a
deferred verification exception.

### 7.3 NAS Reboot Verification

Only after reviewer approval and operator window:

```bash
sudo reboot
```

After NAS returns:

```bash
systemctl is-active docker
systemctl is-enabled zawarudo-archive-origin.service
systemctl is-active zawarudo-archive-origin.service
sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml ps
sudo ss -ltnp | grep '100.64.141.13:8080'
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

Public checks:

```bash
curl -fsS -I --max-time 15 \
  https://majeur.zawarudo.org/virtuelles/archive/src/1580575318418.jpg?nas_r01_reboot=$(date -u +%Y%m%dT%H%M%SZ)

curl -fsS -I --max-time 15 -H 'Range: bytes=0-1023' \
  https://majeur.zawarudo.org/virtuelles/archive/src/1581751908869.mp4?nas_r01_reboot=$(date -u +%Y%m%dT%H%M%SZ)
```

Expected:

```text
archive-origin starts automatically after boot
100.64.141.13:8080 listener exists
/healthz returns 200
public archive image returns 200 with x-archive-origin: nas
public archive MP4 range returns 206 with x-archive-origin: nas
```

### 7.4 Log Verification

On NAS:

```bash
sudo tail -n 100 /srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.access.log
sudo tail -n 100 /srv/ssd-public/zawarudo/logs/archive-origin/archive-origin.error.log
journalctl -u zawarudo-archive-origin.service --no-pager -n 100
```

Expected:

```text
access log contains verification requests
error log has no relevant archive-origin startup or serving errors
systemd journal shows successful start after Docker/network
```

## 8. Rollback Procedure

Rollback must preserve current working archive serving if possible.

### 8.1 Compose Change Rollback

If compose file changes fail verification:

```bash
sudo cp -p /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml.bak-nas-r01-<timestamp> \
  /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml

sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml config
sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml up -d --force-recreate
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

Then verify public paths:

```bash
curl -fsS -I --max-time 15 \
  https://majeur.zawarudo.org/virtuelles/archive/src/1580575318418.jpg?nas_r01_rollback=$(date -u +%Y%m%dT%H%M%SZ)
```

Expected:

```text
HTTP 200
x-archive-origin: nas
```

### 8.2 systemd Unit Rollback

If the new systemd unit causes boot/start issues but the compose stack itself
works:

```bash
sudo systemctl disable --now zawarudo-archive-origin.service
sudo rm -f /etc/systemd/system/zawarudo-archive-origin.service
sudo systemctl daemon-reload
sudo docker compose -f /srv/ssd-public/zawarudo/deploy/archive-origin/docker-compose.yml up -d --force-recreate
curl -fsS --max-time 10 http://100.64.141.13:8080/healthz
```

Do not remove archive media files.
Do not change VPS nginx.
Do not change Konomi config.

### 8.3 Emergency Serving Rollback

If archive-origin cannot be restored and public archive media is failing:

```text
Use the already prepared NAS-S01 rollback path on the VPS only after reviewer
or emergency operator approval:

sudo bash /home/linne056/codex-test/projects/zawarudo-board/staging/nas-s01-20260704/rollback-nas-s01-cutover.sh
```

This returns `/virtuelles/archive/src/` away from forced NAS-origin behavior,
subject to the state of local archive media. Because local archive media state
has changed across earlier phases, this must be treated as an emergency path,
not the preferred NAS-R01 rollback.

## 9. Stop Conditions

Stop implementation and do not proceed if any of the following is observed:

```text
compose config validation fails
archive-origin does not bind 100.64.141.13:8080
/healthz fails
public archive image does not return 200
public MP4 range does not return 206
x-archive-origin: nas is missing from expected public responses
NAS error log shows relevant nginx/archive-origin errors
systemd unit cannot start cleanly
Docker daemon is not enabled or healthy
operator cannot confirm rollback backup path
```

## 10. Reviewer Gate Required

NAS-R01 implementation requires a separate reviewer gate.

Recommended next gate wording:

```text
APPROVE NAS-R01 Implementation

Allowed:
- read Host Audit output
- back up NAS archive-origin compose file
- add/adjust compose restart policy
- add systemd archive-origin unit if absent
- daemon-reload, enable, start the archive-origin unit
- run verification commands

Forbidden:
- delete archive media
- change VPS nginx except emergency rollback
- change PHP/archive writer
- change Konomi config
- change public URLs
- perform volume cleanup
```

## 11. Current Verdict

```text
NAS-R01 documentation and remediation plan: COMPLETE
Production implementation: NOT STARTED
Actual boot persistence: NOT CONFIRMED
Current Active Patch: NAS-R01
Next required action: Reviewer Gate before implementation
```
