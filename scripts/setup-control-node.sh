#!/bin/bash
# =============================================================
# scripts/setup-control-node.sh
# Script setup Ansible di Control Node (laptop/PC/VM kamu)
# Jalankan SEKALI: bash scripts/setup-control-node.sh
# =============================================================

set -e  # Hentikan jika ada error

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Ansible Control Node Setup Script    ${NC}"
echo -e "${BLUE}========================================${NC}"

# ── 1. Cek OS ────────────────────────────────────────────────
echo -e "\n${YELLOW}[1/6] Mengecek OS...${NC}"
if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    echo -e "OS terdeteksi: ${GREEN}${NAME} ${VERSION}${NC}"
else
    echo -e "${RED}OS tidak dikenali. Script ini untuk Ubuntu/Debian.${NC}"
    exit 1
fi

# ── 2. Update dan install dependencies ───────────────────────
echo -e "\n${YELLOW}[2/6] Update sistem dan install dependencies...${NC}"
sudo apt update -y
sudo apt install -y software-properties-common python3 python3-pip git curl

# ── 3. Install Ansible ───────────────────────────────────────
echo -e "\n${YELLOW}[3/6] Install Ansible...${NC}"
sudo apt-add-repository --yes --update ppa:ansible/ansible
sudo apt install -y ansible

echo -e "${GREEN}Ansible versi: $(ansible --version | head -1)${NC}"

# ── 4. Install Ansible Collections yang dibutuhkan ──────────
echo -e "\n${YELLOW}[4/6] Install Ansible Collections...${NC}"
ansible-galaxy collection install community.general
ansible-galaxy collection install ansible.posix

echo -e "${GREEN}Collections berhasil diinstall!${NC}"

# ── 5. Generate SSH Key untuk Ansible ────────────────────────
echo -e "\n${YELLOW}[5/6] Generate SSH Key untuk Ansible...${NC}"
SSH_KEY_PATH="$HOME/.ssh/ansible_id_rsa"

if [[ -f "$SSH_KEY_PATH" ]]; then
    echo -e "${YELLOW}SSH key sudah ada di: $SSH_KEY_PATH${NC}"
else
    ssh-keygen -t ed25519 -f "$SSH_KEY_PATH" -C "ansible-control-node" -N ""
    echo -e "${GREEN}SSH key berhasil dibuat di: $SSH_KEY_PATH${NC}"
fi

echo ""
echo -e "${BLUE}=== PUBLIC KEY (copy ke authorized_keys VM kamu) ===${NC}"
cat "${SSH_KEY_PATH}.pub"
echo -e "${BLUE}=====================================================${NC}"

# ── 6. Verifikasi setup ──────────────────────────────────────
echo -e "\n${YELLOW}[6/6] Verifikasi instalasi...${NC}"
echo -e "Ansible    : ${GREEN}$(ansible --version | head -1)${NC}"
echo -e "Python     : ${GREEN}$(python3 --version)${NC}"
echo -e "SSH Key    : ${GREEN}${SSH_KEY_PATH}${NC}"

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}✅ Control Node setup selesai!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo -e "${YELLOW}Langkah selanjutnya:${NC}"
echo "1. Edit inventory/hosts.yml → ganti IP VM-1 dan VM-2"
echo "2. Distribusikan SSH key:  ansible-playbook playbooks/setup-ssh-keys.yml --ask-pass"
echo "3. Test koneksi:           ansible all -m ping"
echo "4. Jalankan playbook:      ansible-playbook playbooks/site.yml"
echo ""
