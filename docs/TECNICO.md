# Documentación técnica

| Componente | Implementación |
|---|---|
| Base | Debian 13, live-build, XFCE |
| Arranque | live-build por defecto: GRUB en UEFI, syslinux en BIOS |
| Persistencia | LUKS2, AES-XTS 512 bits (AES-256), Argon2id; guarda /home |
| Red | nftables: solo el usuario debian-tor sale; NetworkManager no inicia si falla el firewall |
| Privacidad | MAC aleatoria, journal en RAM, sin swap, init_on_free=1 |
| Disco interno | regla udev: solo lectura y oculto; arranque restringido a USB extraíble |
| Integridad | verify-checksums al arrancar, SHA256SUMS y firma GPG opcional |
| Herramientas | LibreOffice, GIMP, Audacity, Kdenlive, Atril, OCRmyPDF, Recoll, Zim, KeePassXC, mat2, whisper.cpp |

## Límites (lo que NO protege)
- La partición del sistema no está cifrada ni firmada contra un atacante: quien tenga el USB un rato puede modificarlo.
- BIOS/firmware comprometido, keyloggers físicos y lectura de RAM con el equipo encendido.
- El proveedor de internet ve que usás Tor. No hay puentes (bridges) configurados.
- No pasa portales cautivos (Wi-Fi de hotel o aeropuerto).
- El solo lectura es por software: root puede revertirlo.
- mat2 no quita información visible (caras, nombres, marcas de agua).
- La transcripción requiere CPU con AVX2.

## Pruebas pendientes
1. QEMU: `qemu-system-x86_64 -enable-kvm -m 4G -drive if=none,id=u,format=raw,file=pressguard-amd64.iso -device qemu-xhci -device usb-storage,drive=u,removable=on`
2. Dentro del sistema: `pg-verificar`, y capturar tráfico en el router: solo DHCP y conexiones a nodos Tor.
3. Calcular sha256 del disco interno antes y después de una sesión.
4. Probar en varios equipos UEFI y BIOS; crear, desbloquear y actualizar la persistencia.
5. Auditoría y pentest por un tercero.
