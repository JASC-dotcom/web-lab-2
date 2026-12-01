# 1. Initial Deployment and Module Verification

## 1.1. Network and Infrastructure Overview

This laboratory builds upon the two-machine infrastructure deployed in the previous assignment on the `192.168.57.0/24` virtual network:

| Service | Hostname | Vagrant VM | IP Address | Role |
|---|---|---|---|---|
| DNS | `ns1.olimpo.test` | `dns` | `192.168.57.10` | Authoritative master DNS server for `olimpo.test` |
| Web | `mercurio.olimpo.test` | `web` | `192.168.57.11` | Apache 2.4 web server hosting `apolo.olimpo.test` |

> **Warning:** The DNS service on `ns1.olimpo.test` is essential for this lab. If domain resolution fails, neither `curl` nor the virtual hosts will work properly.

---

## 1.2. Baseline Environment Deployment

First, the virtual machines are started from the project root directory using Vagrant.

**Command:**

```bash
vagrant up
```

![Initial Vagrant deployment](img/01-vagrant-up.png)

![Initial Vagrant deployment (end)](img/01-vagrant-up-end.png)

Both virtual machines booted without errors, and the provisioning scripts automatically configured BIND9 on `ns1` and Apache2 on `web`.

---

## 1.3. Verifying Baseline Web Server Status

Before applying any security restrictions, we verify inside `mercurio` (`vagrant ssh web`) that Apache is running and that `apolo.olimpo.test` serves its `DocumentRoot` (`/var/www/apolo.olimpo.test`) as expected.

**Command:**

```bash
systemctl status apache2 --no-pager
curl -I http://apolo.olimpo.test/
ls -la /var/www/apolo.olimpo.test
```

![apache2 status](img/01-apache-status.png)

![Web server and virtual host verification](img/01-initial-curl.png)

![apolo.olimpo.test file permissions verification](img/01-ls-apolo-test.png)

The web server is active and responds with `200 OK` to requests directed at `apolo.olimpo.test`.

---

## 1.4. Checking Apache Authentication Modules

Apache uses a modular architecture where dynamic modules are stored in `/etc/apache2/mods-available` and enabled via symbolic links in `/etc/apache2/mods-enabled` (managed with `a2enmod` and `a2dismod`). To support HTTP Basic Authentication with a local password file, `mod_auth_basic` and `mod_authn_file` must be loaded.

**Command:**

```bash
sudo apache2ctl -M | grep auth
ls -l /etc/apache2/mods-enabled/auth*
```

![Auth Modules](img/01-auth-modules.png)

![Mods enabled](img/01-mods-enabled.png)

As shown in the output, `auth_basic_module`, `authn_core_module`, `authn_file_module`, `authz_core_module`, `authz_host_module`, and `authz_user_module` are already enabled by default on Debian 12, so Apache is ready to handle Basic Authentication.