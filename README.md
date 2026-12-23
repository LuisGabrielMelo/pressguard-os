# PressGuard OS

**Estado: experimental — versión 0.1, sin auditoría independiente.**

PressGuard OS es un proyecto experimental de sistema Linux live basado en Debian 13 (Trixie), `live-build` y XFCE. Su objetivo es reunir herramientas de trabajo y funciones orientadas a la privacidad en un entorno que pueda arrancarse desde un dispositivo USB.

> **Aviso importante:** PressGuard OS todavía no fue auditado de forma independiente. No lo uses para proteger fuentes reales, información confidencial ni situaciones de alto riesgo. Las funciones de seguridad pueden fallar o no comportarse como se espera en todos los equipos. Para una necesidad de protección inmediata, consultá una distribución mantenida y auditada, como [Tails](https://tails.net/).

## Características previstas / implementadas en esta versión

Según la configuración y los scripts incluidos en este repositorio, el proyecto incorpora:

- Base Debian 13 (Trixie), entorno XFCE y construcción mediante `live-build`.
- Configuración de firewall con `nftables` y reglas de red orientadas a limitar el tráfico directo.
- Integración de Tor y acceso a Tor Browser.
- Opción de persistencia en USB mediante LUKS2.
- Configuración para mantener el registro del sistema en RAM y desactivar swap.
- Herramientas de escritorio y trabajo: LibreOffice, GIMP, Audacity, Kdenlive, Atril, OCRmyPDF, Recoll, Zim y KeePassXC.
- Herramientas para limpiar metadatos y transcribir audio mediante `mat2` y `whisper.cpp`.
- Scripts de compilación, creación/actualización de USB y verificaciones básicas.

Estas características describen la configuración del código; **no constituyen una certificación de seguridad**. La efectividad real requiere pruebas en hardware y auditoría.

## Estado del proyecto

Esta es una versión temprana. La documentación técnica enumera pruebas pendientes, entre ellas:

- Pruebas de arranque en máquinas virtuales y equipos físicos (UEFI y BIOS).
- Verificación del tráfico de red y de que no exista salida directa fuera de Tor.
- Comprobación de que los discos internos no se modifiquen.
- Pruebas de creación, desbloqueo y actualización de la persistencia cifrada.
- Auditoría de seguridad y pruebas de penetración por terceros.

Las contribuciones para probar, documentar y corregir estos aspectos son especialmente bienvenidas.

## Requisitos para compilar

El script de construcción está preparado para ejecutarse como `root` en:

- Debian 13 (Trixie).
- Arquitectura `amd64`.
- Aproximadamente 30 GB de espacio libre, según el manual del proyecto.
- Conexión a Internet para descargar paquetes y dependencias.

La compilación descarga componentes externos. Revisá `build.sh` antes de ejecutarlo y verificá las fuentes, versiones, firmas y hashes utilizados.

## Compilar la imagen ISO

Cloná el repositorio:

```bash
git clone https://github.com/USUARIO/pressguard-os.git
cd pressguard-os
```

Reemplazá `USUARIO` por el nombre de la cuenta u organización que aloje el repositorio.

En Debian 13, ejecutá:

```bash
sudo ./build.sh
```

El script genera `pressguard-amd64.iso` y un archivo `SHA256SUMS`. La firma GPG es opcional y requiere configurar una clave:

```bash
sudo GPG_KEY=tu-correo-o-id-de-clave ./build.sh
```

No distribuyas una ISO como versión estable hasta completar las pruebas documentadas y revisar los resultados.

### Compilación desde Windows

El manual del proyecto incluye esta alternativa con Docker Desktop, desde PowerShell y dentro de la carpeta del proyecto:

```powershell
docker run --rm -it --privileged -v "${PWD}:/src" debian:trixie bash -c "cp -a /src /build && /build/build.sh && cp /build/pressguard-amd64.iso /build/SHA256SUMS /src/"
```

La compilación requiere recursos importantes y permisos elevados. Usá un entorno de prueba y revisá los riesgos antes de ejecutarla.

## Crear un USB

El script `crear-usb.sh` está pensado para ejecutarse en Linux con permisos de administrador. Ejemplo:

```bash
lsblk -o NAME,SIZE,TRAN,RM,MODEL
sudo ./crear-usb.sh pressguard-amd64.iso /dev/sdX --persistencia
```

**PELIGRO: este procedimiento sobrescribe el dispositivo seleccionado y puede destruir todos sus datos.** Reemplazá `/dev/sdX` únicamente por el dispositivo USB correcto. Comprobá cuidadosamente el modelo, tamaño y nombre antes de confirmar. Nunca ejecutes el comando sobre un disco interno.

La opción `--persistencia` crea una partición cifrada. La frase de paso debe tener al menos 20 caracteres según el script. Si se pierde, los datos pueden quedar irrecuperables.

Para actualizar un USB con persistencia existente, consultá primero `docs/MANUAL.md` y `docs/TECNICO.md`; no realices la operación con datos importantes sin una copia de seguridad verificada.

## Documentación

- [Manual de usuario](docs/MANUAL.md)
- [Documentación técnica](docs/TECNICO.md)

Leé ambos documentos antes de compilar o utilizar el sistema.

## Cómo contribuir

¡Las contribuciones son bienvenidas! Podés colaborar con:

- Reportes reproducibles de errores.
- Pruebas en máquinas virtuales y hardware físico.
- Mejoras de documentación y traducciones.
- Correcciones de accesibilidad y usabilidad.
- Revisión de scripts, dependencias y configuración.
- Pruebas de seguridad responsables.

### Proceso sugerido

1. Abrí un *Issue* para describir el problema o propuesta.
2. Hacé un fork del repositorio.
3. Creá una rama para tu cambio:

   ```bash
   git checkout -b tipo/descripcion-breve
   ```

4. Realizá cambios pequeños y documentá cómo probarlos.
5. Ejecutá las pruebas aplicables y comprobá los resultados.
6. Enviá un *Pull Request* explicando qué cambiaste, por qué y cómo lo verificaste.

No incluyas datos personales, información de fuentes, claves, contraseñas, tokens, archivos de persistencia ni material confidencial en Issues o Pull Requests.

Hasta que exista un archivo `CONTRIBUTING.md`, coordiná las contribuciones mediante Issues y Pull Requests y esperá la revisión del mantenedor antes de considerar integrado un cambio.

## Reportar vulnerabilidades

No publiques detalles explotables de una vulnerabilidad en un Issue público. Contactá de forma privada al mantenedor del proyecto para coordinar una divulgación responsable. Antes de publicar el repositorio, agregá en `SECURITY.md` un canal de contacto que realmente controles.

## Licencia

Todavía no se especifica una licencia para este repositorio. **No asumas que el código puede reutilizarse, modificarse o redistribuirse libremente hasta que se agregue una licencia válida.** Antes de elegirla, revisá también las licencias de las herramientas y componentes de terceros incluidos o descargados por el proceso de compilación.

## Descargo de responsabilidad

Este software se proporciona con fines de desarrollo, prueba y evaluación, sin garantías de funcionamiento, disponibilidad o adecuación para un propósito particular. El usuario es responsable de evaluar los riesgos, proteger sus datos y verificar el software antes de utilizarlo. La presencia de herramientas de privacidad o cifrado no garantiza anonimato ni protección frente a un adversario determinado.
# pressguard-os
