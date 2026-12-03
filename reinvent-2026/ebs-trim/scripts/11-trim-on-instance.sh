#!/usr/bin/env bash
# Se ejecuta DENTRO de la instancia. Uso: VOL_NOTRIM=vol-... VOL_TRIM=vol-... sudo -E bash $0 <setup|write N|delete-trim|status>
set -euo pipefail
: "${VOL_NOTRIM:?}" "${VOL_TRIM:?}"

dev_for() {  # En Nitro el número de serie NVMe es el id del volumen sin guion
  local serial="${1/-/}"
  lsblk -dno NAME,SERIAL | awk -v s="$serial" '$2==s {print "/dev/"$1}'
}
declare -A DEV=( [notrim]="$(dev_for "$VOL_NOTRIM")" [trim]="$(dev_for "$VOL_TRIM")" )

case "${1:-}" in
  setup)
    systemctl disable --now fstrim.timer 2>/dev/null || true   # controlamos el TRIM a mano
    for r in notrim trim; do
      mkfs.ext4 -q -F -E nodiscard "${DEV[$r]}"
      mkdir -p "/mnt/$r" && mount -o defaults "${DEV[$r]}" "/mnt/$r"   # sin -o discard
    done
    lsblk --discard; df -h /mnt/notrim /mnt/trim ;;
  write)
    GB="${2:?indica GB}"
    for r in notrim trim; do
      dd if=/dev/urandom of="/mnt/$r/data-$(date +%s).bin" bs=1M count=$((GB*1024)) oflag=direct status=progress
    done
    sync; df -h /mnt/notrim /mnt/trim ;;
  delete-trim)
    for r in notrim trim; do
      rm -f /mnt/$r/data-*.bin
    done
    sync
    for r in notrim trim; do echo "fstrim $r:"; fstrim -v "/mnt/$r" || true; done ;;
  status)
    lsblk --discard; df -h /mnt/notrim /mnt/trim ;;
  *) echo "Uso: $0 <setup|write N|delete-trim|status>"; exit 1 ;;
esac
