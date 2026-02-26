# 🚀 Ansible Project — 2 Ubuntu VM Setup

Project ini mengelola **2 Ubuntu VM** menggunakan Ansible dengan struktur best practice.

---

## 📁 Struktur Project

```
ansible-project/
├── ansible.cfg                    # Konfigurasi Ansible utama
├── inventory/
│   ├── hosts.yml                  # Daftar server (VM-1 & VM-2)
│   ├── group_vars/
│   │   ├── all.yml                # Variabel untuk semua server
│   │   └── webservers.yml         # Variabel khusus webserver
│   └── host_vars/
│       ├── vm-01.yml              # Variabel khusus VM-1
│       └── vm-02.yml              # Variabel khusus VM-2
├── playbooks/
│   ├── site.yml                   # Master playbook (entry point)
│   ├── setup-ssh-keys.yml         # Setup SSH key (jalankan pertama kali)
│   └── update-servers.yml         # Update & upgrade semua server
├── roles/
│   ├── common/                    # Role dasar semua server
│   │   ├── tasks/
│   │   │   ├── main.yml
│   │   │   ├── firewall.yml
│   │   │   ├── ssh-hardening.yml
│   │   │   └── ntp.yml
│   │   ├── handlers/main.yml
│   │   ├── templates/
│   │   │   ├── motd.j2
│   │   │   └── chrony.conf.j2
│   │   ├── defaults/main.yml
│   │   └── meta/main.yml
│   └── webserver/                 # Role Nginx web server
│       ├── tasks/main.yml
│       ├── handlers/main.yml
│       ├── templates/
│       │   ├── nginx.conf.j2
│       │   ├── vhost.conf.j2
│       │   └── index.html.j2
│       ├── defaults/main.yml
│       └── meta/main.yml
├── scripts/
│   └── setup-control-node.sh     # Script install Ansible di control node
└── .github/
    └── workflows/
        └── ansible-lint.yml       # CI/CD: lint otomatis saat push
```

---

## ⚡ Quick Start

### Langkah 1 — Setup Control Node

```bash
# Di laptop/PC kamu (control node)
bash scripts/setup-control-node.sh
```

### Langkah 2 — Edit Inventory

```bash
# Ganti IP address sesuai VM kamu
nano inventory/hosts.yml
```

Ubah:
```yaml
vm-01:
  ansible_host: 192.168.1.10   # ← IP VM-1 kamu
vm-02:
  ansible_host: 192.168.1.11   # ← IP VM-2 kamu
```

### Langkah 3 — Distribusi SSH Key (sekali saja)

```bash
# Jalankan SEKALI dengan password SSH
ansible-playbook playbooks/setup-ssh-keys.yml --ask-pass
```

### Langkah 4 — Test Koneksi

```bash
ansible all -m ping
```

Output yang diharapkan:
```
vm-01 | SUCCESS => { "ping": "pong" }
vm-02 | SUCCESS => { "ping": "pong" }
```

### Langkah 5 — Deploy Semua Konfigurasi

```bash
ansible-playbook playbooks/site.yml
```

---

## 🔧 Perintah Berguna

```bash
# Cek syntax playbook tanpa eksekusi
ansible-playbook playbooks/site.yml --syntax-check

# Dry run (simulasi tanpa perubahan nyata)
ansible-playbook playbooks/site.yml --check --diff

# Jalankan hanya task dengan tag tertentu
ansible-playbook playbooks/site.yml --tags "nginx"
ansible-playbook playbooks/site.yml --tags "firewall"

# Jalankan hanya ke VM tertentu
ansible-playbook playbooks/site.yml --limit vm-01

# Update & upgrade semua server
ansible-playbook playbooks/update-servers.yml

# List semua host
ansible all --list-hosts

# Cek facts (info sistem) sebuah host
ansible vm-01 -m setup | less

# Ad-hoc command: cek uptime semua server
ansible all -a "uptime"

# Ad-hoc command: restart nginx di semua webserver
ansible webservers -b -a "systemctl restart nginx"
```

---

## 🔑 Variabel Priority (dari tertinggi ke terendah)

```
1. Extra vars (-e "var=value")
2. host_vars/vm-01.yml       ← Khusus satu host
3. group_vars/webservers.yml ← Semua host dalam group
4. group_vars/all.yml        ← Semua host
5. roles/*/defaults/main.yml ← Default nilai role
```

---

## 🛡️ Best Practices yang Diterapkan

- **Idempotent**: Playbook aman dijalankan berulang kali
- **Tags**: Gunakan `--tags` untuk jalankan bagian tertentu saja
- **Handlers**: Restart service hanya jika ada perubahan
- **Vault**: Gunakan `ansible-vault` untuk enkripsi secrets
- **Lint**: ansible-lint otomatis berjalan di CI/CD saat push
- **Dry run**: Selalu `--check` sebelum apply ke production
- **Serial**: Rolling update (satu per satu) untuk production

---

## 🔐 Enkripsi Secrets dengan Ansible Vault

```bash
# Buat file vault untuk password/secrets
ansible-vault create inventory/group_vars/all/vault.yml

# Edit file vault yang sudah ada
ansible-vault edit inventory/group_vars/all/vault.yml

# Jalankan playbook dengan vault
ansible-playbook playbooks/site.yml --ask-vault-pass
```

---

## 📋 Yang Dilakukan Playbook ini

| Role | Task |
|------|------|
| common | Set timezone (Asia/Jakarta), install paket dasar |
| common | Konfigurasi UFW Firewall (allow SSH, HTTP, HTTPS) |
| common | SSH Hardening (disable root login, password auth) |
| common | NTP dengan Chrony (server Indonesia) |
| common | Set MOTD (Message of the Day) |
| webserver | Install & konfigurasi Nginx |
| webserver | Deploy virtual host + security headers |
| webserver | Buat web root + halaman index |
