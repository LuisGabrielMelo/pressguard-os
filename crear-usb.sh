#!/bin/bash
# Uso: sudo ./crear-usb.sh pressguard-amd64.iso /dev/sdX [--persistencia|--actualizar]
set -euo pipefail
ISO=${1:?falta la ISO}; DEV=${2:?falta el dispositivo}; MODO=${3:-}
START=16777216   # sector de 8 GiB: la persistencia siempre empieza aquí
die(){ echo "ERROR: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "ejecutar con sudo"
for c in lsblk sfdisk cryptsetup mkfs.ext4 sha256sum partprobe udevadm blockdev; do
  command -v $c >/dev/null || die "falta $c"; done
[[ -z $MODO || $MODO == --persistencia || $MODO == --actualizar ]] || die "opción desconocida"
[[ -f $ISO ]] || die "no existe $ISO"
[[ $(lsblk -dno TYPE "$DEV") == disk && $(lsblk -dno TRAN "$DEV") == usb ]] || die "$DEV no es un disco USB"
[[ $(lsblk -dno RM "$DEV" | tr -d ' ') == 1 ]] || die "el USB no se declara extraíble: PressGuard no arrancaría"
[[ $(blockdev --getss "$DEV") == 512 ]] || die "solo sectores de 512 bytes"
[[ -z $(lsblk -no MOUNTPOINTS "$DEV" | tr -d ' \n') ]] || die "desmontá primero el USB"
(( $(stat -c%s "$ISO") < START*512 )) || die "la ISO supera 8 GiB"

D=$(dirname "$(readlink -f "$ISO")")
( cd "$D" && grep " $(basename "$ISO")\$" SHA256SUMS | sha256sum -c - ) || die "checksum inválido o ausente"
if [[ -n ${PG_KEYRING:-} ]]; then
  gpgv --keyring "$PG_KEYRING" "$D/SHA256SUMS.asc" "$D/SHA256SUMS" || die "firma inválida"
else echo "AVISO: firma GPG no verificada (definí PG_KEYRING)"; fi

part(){ lsblk -lnpo NAME,START "$DEV" | awk -v s=$START '$2==s{print $1}'; }
if [[ $MODO == --actualizar ]]; then
  P=$(part); [[ -n $P ]] && cryptsetup isLuks "$P" || die "no encuentro la persistencia"
fi
if [[ $MODO == --persistencia ]]; then
  (( $(blockdev --getsize64 "$DEV") > START*512 + 1073741824 )) || die "USB chico: usá 16 GB o más"
  read -rsp "Frase de paso (mín. 20 caracteres): " A; echo
  read -rsp "Repetila: " B; echo
  [[ $A == "$B" && ${#A} -ge 20 ]] || die "no coinciden o es corta"
fi

lsblk -o NAME,SIZE,MODEL,SERIAL "$DEV"
[[ $MODO == --actualizar ]] || echo "SE BORRARÁ TODO, incluida cualquier persistencia anterior."
read -rp "Escribí $DEV para continuar: " R; [[ $R == "$DEV" ]] || die "cancelado"
dd if="$ISO" of="$DEV" bs=4M conv=fsync status=progress
partprobe "$DEV"; udevadm settle
[[ -n $MODO ]] || exit 0

echo "start=$START, type=L" | sfdisk --append --force "$DEV"
partprobe "$DEV"; udevadm settle
P=$(part); [[ -n $P ]] || die "no se creó la partición"
if [[ $MODO == --actualizar ]]; then
  cryptsetup isLuks "$P" || die "la partición no es LUKS"; echo "Actualizado; datos conservados."; exit 0
fi
M=$(mktemp -d)
trap 'umount "$M" 2>/dev/null; cryptsetup close pgdata 2>/dev/null; rmdir "$M"' EXIT
printf %s "$A" | cryptsetup luksFormat --batch-mode --type luks2 --cipher aes-xts-plain64 \
  --key-size 512 --pbkdf argon2id --key-file - "$P"
printf %s "$A" | cryptsetup open --key-file - "$P" pgdata
mkfs.ext4 -q -L persistence /dev/mapper/pgdata
mount /dev/mapper/pgdata "$M"
echo "/home" > "$M/persistence.conf"
echo "USB listo con persistencia cifrada."
