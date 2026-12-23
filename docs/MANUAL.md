# PressGuard OS: manual

**Estado: versión 0.1, sin auditar. No la uses con fuentes reales hasta probarla y revisarla.**
Si hoy hay una persona en riesgo, usá Tails (https://tails.net), que ya es un sistema mantenido para esto.

## 1. Compilar la ISO (una vez al mes como mínimo)
En Debian 13: `sudo ./build.sh` (unos 30 GB libres).
En Windows con Docker Desktop, desde PowerShell, dentro de la carpeta del proyecto:

    docker run --rm -it --privileged -v "${PWD}:/src" debian:trixie bash -c "cp -a /src /build && /build/build.sh && cp /build/pressguard-amd64.iso /build/SHA256SUMS /src/"

Para firmar en Linux: `sudo GPG_KEY=tu@correo ./build.sh` y distribuí tu clave pública por otro canal.

## 2. Crear el USB (Linux, pendrive de 16 GB o más)
    lsblk -o NAME,SIZE,TRAN,RM,MODEL
    sudo ./crear-usb.sh pressguard-amd64.iso /dev/sdX --persistencia
Frase de paso: 6 o más palabras al azar, en minúsculas (así no cambia con la distribución del teclado). Si la perdés, los datos no se recuperan.

## 3. Uso
- Arrancá desde el USB (menú de arranque: F12, F9 o Esc según el equipo) e ingresá la frase.
- Usuario `user`, clave `live`. **Cambiala apenas entres** (se abre sola la terminal).
- Guardá todo dentro de tu carpeta personal; la base de KeePassXC, en `~/Fuentes`.
- Hora: el sistema usa UTC. Si Tor no conecta: `sudo timedatectl set-time "AAAA-MM-DD HH:MM:SS"` (en UTC).
- Retirar el USB apaga el equipo al instante. Es para emergencias: lo no guardado se pierde.
- No instales extensiones en Tor Browser: te vuelven identificable. Para separar identidades usá "Nueva identidad".

## 4. Actualizar sin perder datos
Hacé una copia cifrada, compilá la ISO nueva y ejecutá `sudo ./crear-usb.sh pressguard-amd64.iso /dev/sdX --actualizar`.

## 5. Restaurar una copia
    gpg -d pressguard-FECHA.tar.gpg | tar -xf - -C ~
