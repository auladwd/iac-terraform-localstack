#!/usr/bin/env bash
set -euo pipefail

if [ -n "${SSH_PUBLIC_KEY:-}" ]; then
  mkdir -p /home/ansible/.ssh
  printf '%s\n' "$SSH_PUBLIC_KEY" > /home/ansible/.ssh/authorized_keys
  chown -R ansible:ansible /home/ansible/.ssh
  chmod 0700 /home/ansible/.ssh
  chmod 0600 /home/ansible/.ssh/authorized_keys
fi

exec /usr/sbin/sshd -D -e
