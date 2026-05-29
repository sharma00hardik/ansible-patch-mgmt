# Automated Package Management & Patch Deployment

Ansible-based automation for package installation, security patching, and compliance reporting across RHEL/CentOS fleets.

---

## What It Does

- Runs a pre-update snapshot capturing system state before any changes
- Applies patches based on a configurable mode: security-only, full update, or specific packages
- Configures local yum/dnf repositories via Jinja2 templates
- Verifies critical services are running after updates
- Generates per-host compliance reports and pulls them back to the control node

---

## Project Structure

```
ansible-patch-mgmt/
├── inventory/
│   └── hosts.ini               # Server inventory (local + RHEL fleet)
├── group_vars/
│   └── all.yml                 # Shared variables and patch configuration
├── roles/
│   └── patch_management/
│       ├── tasks/main.yml      # Core task sequence
│       ├── templates/local.repo.j2  # Jinja2 yum repo template
│       └── handlers/main.yml   # Conditional reboot handler
├── scripts/
│   ├── pre_update_snapshot.sh  # Captures system state before patching
│   ├── post_update_verify.sh   # Verifies services after patching
│   └── generate_report.sh      # Produces patch compliance report
├── reports/                    # Compliance reports fetched from remote hosts
└── site.yml                    # Playbook entry point
```

---

## Prerequisites

- Ansible 2.9+
- Control node: any Linux/macOS machine
- Managed nodes: RHEL 8/9 or CentOS Stream (sudo access required)

---

## Quick Start

**1. Clone the repo**
```bash
git clone https://github.com/YOUR_USERNAME/ansible-patch-mgmt.git
cd ansible-patch-mgmt
```

**2. Test locally first**

The inventory already has `localhost` configured for local testing:
```bash
ansible-playbook -i inventory/hosts.ini site.yml
```

**3. Deploy to real servers**

Edit `inventory/hosts.ini` and uncomment your servers:
```ini
[webservers]
web01 ansible_host=192.168.1.101 ansible_user=ec2-user
```

Update `site.yml` to target your group:
```yaml
hosts: webservers
```

Then run:
```bash
ansible-playbook -i inventory/hosts.ini site.yml
```

---

## Patch Modes

Set `patch_mode` in `group_vars/all.yml`:

| Mode       | Description                                      |
|------------|--------------------------------------------------|
| `packages` | Installs a defined list of packages (default)   |
| `security` | Applies security-only patches via dnf --security |
| `full`     | Full system update — all available packages      |

---

## Local Yum Repository

To configure a local repo, edit `group_vars/all.yml`:
```yaml
local_repo_enabled: true
local_repo_name: rhel-local
local_repo_baseurl: "http://your-internal-repo/rhel9/baseos"
local_repo_gpgcheck: 0
```

Ansible will deploy the repo file to `/etc/yum.repos.d/local.repo` on all managed hosts using the Jinja2 template.

---

## Compliance Reports

After each run, per-host reports are saved under `reports/` on the control node:
```
reports/
└── localhost/
    └── tmp/
        └── patch_reports/
            └── report_localhost_2025-01-15.txt
```

Each report contains:
- OS version and running kernel
- Pending security updates
- Recently updated packages
- Full installed package list with versions

---

## Tech Stack

- **Ansible** — orchestration and idempotent task execution
- **Bash** — pre/post update scripting and report generation
- **RHEL / dnf** — package management and security patching
- **Jinja2** — dynamic repo file templating
