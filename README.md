# HTTP Lab 2: Security, `.htaccess`, and Access Control

Author: Jose Antonio Santiago Cabrera

Directory-level authentication and network-based access control on an Apache 2.4 web server (`mercurio.olimpo.test`), backed by an authoritative BIND9 DNS server (`ns1.olimpo.test`) and automated with Vagrant, shell provisioning, Ansible, and HURL.

## Network Layout

| Machine | Vagrant Name | Role | IP Address |
|---|---|---|---|
| `ns1.olimpo.test` | `dns` | Authoritative DNS server (master + reverse zone) | `192.168.57.10/24` |
| `mercurio.olimpo.test` | `web` | Apache 2.4 web server (`apolo.olimpo.test`) | `192.168.57.11/24` |

## Security Controls Summary (`apolo.olimpo.test`)

| Protected Path | Mechanism | Rule / Configuration | Expected Behavior |
|---|---|---|---|
| `/privado/` | `.htaccess` + HTTP Basic Auth | `AllowOverride AuthConfig`, `AuthUserFile /etc/apache2/.htpasswd-apolo` (bcrypt `-B`), `Require valid-user` (`alumno`) | `401` without valid credentials; `200` for `alumno`; `403` on `.htaccess` |
| `/solo-ip/` | IP-based access control | `<RequireAll>` with `Require all granted` and `Require not ip 192.168.57.1` | `403` from host (`192.168.57.1`); `200` from `ns1` (`192.168.57.10`) |
| `/solo-dominio/` | Domain-based access control (FCrDNS) | `<RequireAll>` with `Require all granted` and `Require not host olimpo.test` | `403` from `ns1.olimpo.test`; `200` from host (`192.168.57.1`) |

## Repository Structure

```text
.
├── Vagrantfile                 # dns and web VMs (with curl preinstalled on dns)
├── dns-provision.sh            # BIND9 forward and reverse zone provisioning
├── apache2-provision.sh        # Automated Apache security setup
├── weblab-2-apolo.hurl         # HURL automated test suite
├── ansible/                    # Alternative Ansible automation
│   ├── inventory.ini
│   └── playbook.yml
├── files/
│   ├── apolo.olimpo.test/      # DocumentRoot with /privado, /solo-ip, and /solo-dominio
│   ├── atenea.olimpo.test/     # Secondary virtual host DocumentRoot
│   ├── mercurio.olimpo.test/   # Apache VirtualHost and server configs
│   └── ns1.olimpo.test/        # BIND9 configuration and zone files
└── doc/                        # Step-by-step documentation and screenshots
    └── img/
```

## How to Run

Deploy the entire environment from scratch:

```bash
vagrant up
```

*(Optional)* Apply the web server security configuration with Ansible:

```bash
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml
```

## Testing with HURL

With `192.168.57.11 apolo.olimpo.test` temporarily added to the host `hosts` file:

```bash
hurl --test --variable site=apolo.olimpo.test weblab-2-apolo.hurl
```

## Documentation

| Section | Document | Description |
|---|---|---|
| 1 | [doc/01-initial-setup.md](doc/01-initial-setup.md) | Baseline deployment and Apache authentication modules |
| 2 | [doc/02-htaccess-setup.md](doc/02-htaccess-setup.md) | Protecting `/privado` with `.htaccess` and Basic Authentication |
| 3 | [doc/03-ip-restriction.md](doc/03-ip-restriction.md) | Restricting access to `/solo-ip` by client IP address |
| 4 | [doc/04-domain-restriction.md](doc/04-domain-restriction.md) | Restricting access to `/solo-dominio` by client domain name |
| 5 | [doc/05-hurl-tests.md](doc/05-hurl-tests.md) | Automated verification using HURL |
| 6 | [doc/06-automation.md](doc/06-automation.md) | Infrastructure automation with shell scripts and Ansible |
| 7 | [doc/07-final-deployment.md](doc/07-final-deployment.md) | End-to-end validation from scratch |