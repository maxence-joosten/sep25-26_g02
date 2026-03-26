# Demo problems Iteration 1

## Testing
- ~~vlan names incorrectly configured~~
- fix reverseproxy hardening
- ~~windows~~
  - ~~client execution policy~~
  - ~~client firewall~~
  - ~~server ip~~
  - ~~server firewall~~

## demo

- tftp
  - Pushing to tftp --> perms issue.
  - Fixed by changing to `777` but **not safe**.
  - [ ] find correct perms to do this safely.
- rp
  - `headers-more` failed to install.
  - Normal hardening was good, but expansion did not work.
  - [ ] Fix installation of `headers-more` to do full hardening.
  - [ ] When `www` is not used, it should also go to webserver.
- web
  - Webserver did not load.
  - Forgot to add `www` to `WP_HOME` definition in config.
  - Added this to the config and it worked fine.
