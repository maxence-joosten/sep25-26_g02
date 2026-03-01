# Test Nextcloud without DNS

Use this when the AD/DNS server is down.

## Goal

Verify that `https://nextcloud.l01-thematrix.internal` works through the reverse proxy.

## Prerequisites

- Reverse Proxy & Nextcloud vagrant vm's are ready
- Reverse proxy IP: `192.168.102.210`
- Nextcloud IP: `192.168.102.197`

## Option 1 (recommended): temporary hosts entry

Add this line on the client:

```text
192.168.102.210 nextcloud.l01-thematrix.internal
```

- Windows hosts file: `C:\Windows\System32\drivers\etc\hosts`
- Linux hosts file: `/etc/hosts`

On Windows, then run:

```powershell
ipconfig /flushdns
```

## Option 2: one-shot curl test

```bash
curl -k --resolve nextcloud.l01-thematrix.internal:443:192.168.102.210 \
  https://nextcloud.l01-thematrix.internal
```

## Validate

1. Open `https://nextcloud.l01-thematrix.internal`
2. You should see the Nextcloud login page
3. Log in with the local user (`student1`), not AD

## Cleanup

Remove the temporary hosts entry after DNS is back.

