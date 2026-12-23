#!/bin/bash
# Genera la ISO de PressGuard. Ejecutar como root en Debian 13 (trixie) amd64.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
[[ $EUID -eq 0 ]] || { echo "Ejecutar como root"; exit 1; }
apt-get update
apt-get install -y live-build curl gpg gpgv gpg-agent dirmngr jq xz-utils git cmake g++ make ca-certificates

TB_FPR=EF6E286DDA85EA2A4BA7DE684E2C6E8793298290
WHISPER_REF=d1be6fde11ac6e0407606b4e42fe72d34add8037   # v1.9.5
MODEL_SHA1=55356645c2b361a969dfd0ef2c5a50d530afd8d5    # ggml-small.bin
INC=config/includes.chroot_after_packages
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT

# Tor Browser: solo se acepta si la firma es de la clave oficial
V=${TB_VERSION:-$(curl -fsS https://aus1.torproject.org/torbrowser/update_3/release/download-linux-x86_64.json | jq -er .version)}
F=tor-browser-linux-x86_64-$V.tar.xz
curl -fLo "$W/$F" "https://dist.torproject.org/torbrowser/$V/$F"
curl -fLo "$W/$F.asc" "https://dist.torproject.org/torbrowser/$V/$F.asc"
install -d -m700 "$W/gpg"
gpg --homedir "$W/gpg" --auto-key-locate nodefault,wkd --locate-keys torbrowser@torproject.org
gpg --homedir "$W/gpg" --export "$TB_FPR" > "$W/tor.keyring"
gpgv --keyring "$W/tor.keyring" "$W/$F.asc" "$W/$F"
rm -rf "$INC/etc/skel/.local/share/tor-browser"; mkdir -p "$INC/etc/skel/.local/share"
tar -xJf "$W/$F" -C "$INC/etc/skel/.local/share"

# Transcripción offline: whisper.cpp fijado a un commit y modelo con checksum
git clone -q https://github.com/ggml-org/whisper.cpp "$W/w"
git -C "$W/w" checkout -q "$WHISPER_REF"
cmake -S "$W/w" -B "$W/w/b" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DGGML_NATIVE=OFF
cmake --build "$W/w/b" -j"$(nproc)" --target whisper-cli
install -Dm755 "$W/w/b/bin/whisper-cli" "$INC/usr/local/bin/whisper-cli"
curl -fLo "$W/model" https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin
echo "$MODEL_SHA1  $W/model" | sha1sum -c
install -Dm644 "$W/model" "$INC/usr/local/share/pressguard/ggml-small.bin"

install -Dm755 tests/verificar.sh "$INC/usr/local/bin/pg-verificar"
lb clean
lb config --distribution trixie --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --binary-images iso-hybrid --debian-installer none \
  --security true --updates true --checksums sha256 --iso-volume PRESSGUARD \
  --bootappend-live "boot=live components live-media=removable-usb persistence persistence-encryption=luks persistence-media=removable-usb live-config.noautologin live-config.nocomponents=sudo,policykit live-config.locales=es_AR.UTF-8 live-config.keyboard-layouts=latam live-config.timezone=Etc/UTC verify-checksums init_on_free=1 init_on_alloc=1 systemd.swap=0"
lb build
mv live-image-amd64.hybrid.iso pressguard-amd64.iso
sha256sum pressguard-amd64.iso > SHA256SUMS
if [[ -n ${GPG_KEY:-} ]]; then gpg --yes -a -u "$GPG_KEY" --detach-sign SHA256SUMS; fi
echo "Listo: pressguard-amd64.iso"
