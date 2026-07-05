# Milestone — Phase 2C Complete

**Project:** Zawarudo Board — `virtuelles/archive/src` NAS mirror-first migration  
**Phase:** Phase 2C — VPS nginx local-first + NAS fallback  
**Date:** 2026-06-29  
**Status:** COMPLETE — ALL VERIFICATION PASSED

## Summary

Production VPS nginx now contains the approved local-first archive media location and NAS fallback named location. The config was tested with `sudo nginx -t`, gracefully reloaded by manual operator action, and functionally verified.

## Applied Production Change

Production file:

```text
/etc/nginx/sites-available/majeur.zawarudo.org
```

Added blocks:

```nginx
location ^~ /virtuelles/archive/src/ {
    try_files $uri @archive_nas;
}

location @archive_nas {
    proxy_pass http://100.64.141.13:8080;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header Connection "";
    proxy_set_header Range $http_range;
    proxy_set_header If-Range $http_if_range;
    proxy_connect_timeout 2s;
    proxy_read_timeout 30s;
    proxy_send_timeout 10s;
    add_header X-Archive-Origin nas always;
}
```

Backup:

```text
/etc/nginx/sites-available/majeur.zawarudo.org.bak.phase2c-1-20260629
```

## Verification

- `sudo nginx -t`: PASS
- graceful reload: PASS
- local-first image: PASS (`HTTP/2 200`, no `X-Archive-Origin`)
- Range request: PASS (`HTTP/2 206`, `Content-Range: bytes 0-1023/436611`)
- missing-file fallback: PASS (`HTTP/2 404`, `X-Archive-Origin: nas`)
- NAS access log: PASS, fallback request observed in `archive-origin.access.log`
- NAS error log: PASS, `0 bytes`
- VPS access log: PASS by manual root read
  - Local-first log: PASS
  - Range log: PASS
  - Fallback log: PASS
  - Overall: PASS

## Constraints Observed

- PHP was not modified.
- Cloudflare was not modified.
- NAS archive-origin was not modified during Phase 2C.
- No Phase 3 work was started.

## Status

Phase 2C Complete. Stop here pending explicit Phase 3 instruction.
