<p align="center">
  <img src="docs/screenshots/logo-bravos.png" alt="BravOS logo" width="120" />
</p>

# BravOS

> Creado por **Nicolas Cruz** — [LinkedIn](https://www.linkedin.com/in/nicolas-cruz00) · [GitHub](https://github.com/NicolasCruz0/BravOS)

Sistema operativo ligero que arranca directamente en Brave, al estilo de ChromeOS Flex.
Instala apps Linux (Flathub y repositorios de Ubuntu), apps web desde Brave y apps Android
(Waydroid), e incluye terminal. **Viene en inglés** y se cambia a español, francés, alemán,
portugués (Brasil) o italiano desde Settings → Language.
Base: Ubuntu 24.04 LTS. Escritorio ligero (labwc + Waybar) con las apps de GNOME
(Archivos, Discos, Tienda…). Se usa desde un USB con persistencia o se instala en disco.

## Capturas

| Arranque, bloqueo e instalador | Temas y apariencia |
| --- | --- |
| ![Arranque, bloqueo e instalador](docs/screenshots/branding-and-boot.png) | ![Temas y apariencia](docs/screenshots/themes-and-appearance.png) |

| Widgets del escritorio | Capturas y grabación de pantalla |
| --- | --- |
| ![Widgets del escritorio](docs/screenshots/desktop-widgets.png) | ![Capturas y grabación de pantalla](docs/screenshots/screenshots-and-recording.png) |

<details>
<summary>Más capturas: audio, pantallas, tienda, VPN, copias de seguridad y cifrado UEFI/LUKS</summary>

![Funciones del sistema e instalador cifrado](docs/screenshots/features-and-installer.png)

</details>

## Construir la ISO

En un PC o máquina virtual con Ubuntu 24.04 y unos 15 GB libres:

```bash
sudo apt install debootstrap squashfs-tools xorriso grub-pc-bin grub-common mtools
sudo ./build.sh
```

Tarda entre 20 y 60 minutos según la conexión. El resultado es `bravos-AAAAMMDD.iso`
(unos 1,5 GB). Para grabarla en un USB: Balena Etcher, Rufus (modo DD) o
`sudo dd if=bravos-*.iso of=/dev/sdX bs=4M status=progress`.

## Usarla desde un USB (con persistencia)

1. Graba la ISO en un USB de 8 GB o más con **Balena Etcher** o **Rufus en modo DD**
   (en Linux: `sudo dd if=bravos-*.iso of=/dev/sdX bs=4M status=progress`).
2. Arranca el PC desde el USB. La opción por defecto, **"BravOS (save changes to the USB drive)"**,
   crea en el primer arranque una partición `writable` con el espacio libre del USB.
3. Desde ese momento se guardan entre reinicios: redes Wi‑Fi, apps instaladas (Linux,
   web y Android), Brave, archivos y ajustes.
4. **"BravOS (try without saving anything)"** arranca limpio y no toca el USB.

Funciona con BIOS antiguas y con UEFI con **Secure Boot activado** (usa el cargador
firmado de Ubuntu). Un USB 3.0 rápido mejora mucho la velocidad, sobre todo con Android.

## Probarla sin USB

```bash
qemu-system-x86_64 -enable-kvm -m 4096 -smp 2 -cdrom bravos-*.iso -vga virtio
```

## Qué hay en cada carpeta

| Ruta | Qué es |
| --- | --- |
| `build.sh` | Construye el sistema y la ISO |
| `packages.list` | Paquetes que se instalan |
| `overlay/etc/dpkg/dpkg.cfg.d/bravos-slim` | Archivos que nunca se instalan (documentación, otros idiomas, firmware que no se usa) |
| `overlay/etc/skel/.config/labwc/` | Compositor: atajos (`rc.xml`) y lo que arranca al iniciar sesión (`autostart`) |
| `overlay/usr/share/bravos/templates/` | Plantillas de la barra, menús, terminal, notificaciones y bordes |
| `overlay/usr/share/bravos/themes/` | Los temas (colores) |
| `overlay/usr/local/bin/bravos-*` | Ajustes, menús, widgets, calendario, bloqueo, pantallas, zoom… |
| `overlay/usr/local/sbin/bravos-*` | Tareas de administrador: primer arranque, Android, restablecer, postinstalación |
| `overlay/usr/local/lib/bravos/` | Textos en seis idiomas, lectura segura de ajustes, descarga segura de claves |
| `overlay/etc/bravos/trusted-keys` | Huellas de las claves de Brave y Waydroid (rellenar antes de publicar) |
| `overlay/etc/sysctl.d/60-bravos.conf` | Endurecimiento del núcleo y de la red |
| `overlay/etc/brave/policies/managed/` | Políticas de Brave |
| `overlay/etc/calamares/` | Instalador en disco |
| `tools/` | Logo, fondos, limpieza del sistema (`slim-rootfs.sh`) y pruebas en QEMU (`qa/`) |
| `.claude/agents/bravos.md` y `.claude/skills/` | El agente del proyecto y sus 10 skills |

## Idioma y teclado

- **Idioma:** Settings → **Language**. Elige entre English, Español, Français, Deutsch,
  Português (Brasil) e Italiano. Pide cerrar sesión y al volver cambian la barra, los menús,
  las apps del sistema (tienda, terminal, Bluetooth, sonido…) y Brave. Se guarda en
  `~/.config/bravos/locale` (con persistencia, sobrevive a los reinicios).
- **Teclado:** Settings → **Keyboard layout**. Se aplica al momento, sin cerrar sesión.
  Por defecto: inglés (US).
- **Zona horaria:** Settings → **Time zone**. Se escribe una ciudad (Madrid, New_York…) y se aplica al momento, sin contraseña. Por defecto UTC; la hora se sincroniza sola por Internet.
- **Añadir un idioma:** copiar un bloque en `overlay/usr/local/lib/bravos/i18n.sh`, traducirlo,
  añadir su `language-pack-xx` en `packages.list`, su locale en `build.sh` y su opción en
  `bravos-language`.
- Los textos de la barra y del menú del fondo se generan al iniciar sesión desde
  `overlay/usr/share/bravos/templates/`: se edita la plantilla, no el archivo de la carpeta personal.

## Settings

| Apartado | Qué contiene |
| --- | --- |
| App Store, Files, Terminal | Tienda (Ubuntu + Flathub), gestor de archivos, terminal |
| Enable Android apps | Instala Waydroid + F-Droid |
| Wi‑Fi, Advanced network, Bluetooth, Sound | Red, Bluetooth y sonido |
| Display › | Pantallas, brillo, **luz nocturna** (20:00–07:00) |
| Do not disturb | Oculta las notificaciones |
| Power mode › | Ahorro, equilibrado o rendimiento (si el PC lo admite) |
| Start/Stop screen recording | Graba la pantalla en la carpeta Vídeos |
| Accessibility › | **Texto grande**, **alto contraste**, **teclado en pantalla** |
| Language, Keyboard layout, Time zone | Idioma, teclado y zona horaria |
| Users and password › | Poner contraseña y pedirla al iniciar |
| System › | **Discos**, **Monitor del sistema**, **Impresoras**, **Firmware**, **Copias de seguridad**, actualizaciones, **restablecer de fábrica**, acerca de |
| Install BravOS on this computer | Solo en el USB live: abre el instalador |

Apps por defecto: Archivos (Nautilus), visor de imágenes (eog), vídeo y música (Celluloid),
editor de texto, calculadora, PDF (Evince) y archivos comprimidos (File Roller).

## Instalar en disco

Desde el USB: Settings → **Install BravOS on this computer** (o "Install BravOS" en el
lanzador). El instalador (Calamares) pide idioma y zona, teclado, disco (borrar todo o
manual, con cifrado opcional) y usuario con contraseña. El sistema instalado entra en la
sesión del usuario y pide su contraseña al iniciar, y conserva idioma y teclado elegidos.

## Restablecer de fábrica (USB)

Settings → System → **Reset to factory settings**. Reinicia y, antes de arrancar, borra
todo lo guardado en el USB (apps, archivos, ajustes). Solo existe en el USB con persistencia.

## Apps Android (Waydroid)

Settings → **Enable Android apps**. Puede pedir confirmación de administrador. Descarga
Android (1–2 GB) y deja instalado **F‑Droid**. Las apps Android aparecen
en el lanzador, cada una en su ventana. Necesita Internet, 4 GB de RAM (mejor 8 GB) y
funciona mejor con gráficas Intel o AMD. Muchas apps de bancos y Netflix no funcionan
porque exigen un Android certificado por Google.

## Uso de la barra

| Icono | Clic | Clic derecho / rueda |
| --- | --- | --- |
| Búho | Todas las aplicaciones (también Super+A o Alt+F1) | |
| Botón naranja | Nueva ventana de Brave | |
| Carpeta | Archivos | |
| CPU / RAM / temperatura | Monitor del sistema | `btop` en la terminal |
| Red | Elegir Wi‑Fi y escribir contraseña | Ajustes de red avanzados |
| Bluetooth | Gestor de dispositivos | Encender / apagar |
| Volumen | Silenciar | Mezclador / rueda sube y baja |
| Brillo | | Rueda sube y baja |
| Punto rojo (solo al grabar) | Parar la grabación | |
| Hora | Calendario (otro clic o Esc lo cierra); mientras está abierto se ocultan los widgets | |
| Engranaje | Menú de ajustes | |
| Encendido | Bloquear, suspender, reiniciar, apagar | |

## Capturas y grabación de pantalla

| Atajo | Qué hace |
| --- | --- |
| `Impr Pant` | Captura de toda la pantalla |
| `Mayús + Impr Pant` o `Super + Mayús + S` | Captura de un área (arrastra para elegirla) |
| `Super + Mayús + R` | Menú de grabación; si ya se está grabando, para |

También desde Settings › Screenshots and recording: captura de toda la pantalla, de un área o dentro de 5 segundos, y grabar toda la pantalla, un área, o **la pantalla y la webcam a la vez**. La webcam aparece en una ventana pequeña, en espejo y siempre encima, en la esquina inferior derecha, así que queda grabada con la pantalla. Se puede mover con Super + arrastrar.

- Las capturas se guardan en Imágenes › Screenshots y además se copian al portapapeles; la notificación muestra la miniatura.
- Los vídeos (MP4) se guardan en Vídeos. El sonido se elige en el menú: ninguno, micrófono o el sonido del ordenador.
- Mientras se graba, la barra muestra un punto rojo con el tiempo; un clic en él para la grabación.

## Asistente con IA (estilo Skydive, con Claude)

Pulsa **Super+Espacio** (o búscalo en las apps como «Asistente de BravOS»), escribe lo que quieres y:

- **Intro: «Hazlo».** Claude mira la pantalla y usa el ordenador por ti: hace clic, escribe, desplaza y usa atajos, paso a paso, hasta terminar.
- **Mayús+Intro: «Muéstrame».** Claude no toca nada: marca con un círculo dónde tienes que hacer clic y te lo explica en una frase.

Mientras trabaja ves un **marco de color** alrededor de la pantalla y una píldora arriba con lo que está haciendo y el botón **Detener**. **Super+Esc** lo detiene al instante.

**Seguridad.**
- Antes de enviar, comprar, borrar, instalar o cambiar ajustes, Claude te pregunta con un diálogo Sí/No. La opción por defecto es No.
- Nunca escribe contraseñas ni datos de tarjetas: te pide que lo hagas tú.
- El texto de las páginas y los correos lo trata como datos, no como órdenes.
- Máximo 60 acciones por tarea.
- Las capturas de pantalla salen del equipo **solo mientras hay una tarea**. Se envían a la API de Anthropic con la clave del usuario, y el propio marco y la píldora no salen en ellas.
- Se guarda un registro corto de acciones (sin capturas ni clave) en `~/.cache/bravos/assistant.log`.

**Configurar:** Ajustes › Asistente.
- **Clave de la API de Claude:** se crea en console.anthropic.com y se guarda en `~/.config/bravos/assistant.key` con permisos 600.
- **Modelo:** Sonnet por defecto; también Opus o Haiku.
- **Antigravity CLI:** el agente de código de Google en el terminal (`agy`). Es opcional: se instala con el instalador oficial de Google, que se muestra en un terminal para que veas qué hace. Antigravity no controla el escritorio; para eso está Claude.

**Cómo funciona:** `bravos-assistant` (Python + GTK layer-shell).
- Usa la herramienta de *computer use* de Claude (`computer_toolset_20260801`).
- Captura con `grim` y reduce la imagen a 1280 px de ancho como máximo.
- El ratón va por `wlrctl` (puntero virtual) y el teclado por `wtype` (teclado virtual).
- Las coordenadas se convierten a la escala real de la pantalla.
- Tiene dos herramientas propias, `ask_user` y `show_hint`.
- Solo se guardan las 3 últimas capturas en la conversación, para ahorrar tokens.

Para probar sin clave ni Internet:

```sh
bravos-assistant --replay tools/qa/assistant-demo.json "abre un terminal"
```

Ese modo reproduce respuestas grabadas.

## Widgets del escritorio

Arriba a la derecha del escritorio: la hora con la fecha, el calendario del mes y el rendimiento (gráfica de CPU de los últimos 2 minutos, RAM, disco y temperatura si el equipo tiene sensor). Usan los colores del tema, quedan detrás de las ventanas y se apagan en Settings › Appearance › Desktop widgets. Gastan unos 44 MB de RAM; la hora se actualiza una vez por minuto y el rendimiento cada 2 segundos.

## Instalar aplicaciones

- **Apps Linux:** Settings → App Store (o clic derecho en el fondo). Busca en Flathub y en los repositorios de Ubuntu.
- **Apps web:** en Brave, menú ☰ → "Guardar y compartir" → "Instalar página como aplicación" (el nombre exacto del menú puede variar según la versión de Brave). Aparece en el lanzador.
- **Terminal:** Ctrl+Alt+T, desde el lanzador o desde Settings. Instalar paquetes: `sudo apt install nombre` o `flatpak install flathub id`.

| Atajo | Acción |
| --- | --- |
| Super+A o Alt+F1 | Todas las aplicaciones |
| Super + y Super − (Super+0 vuelve al 100 %) | Zoom de pantalla |
| Super+B | Nueva ventana de Brave |
| Ctrl+Alt+T | Terminal |
| Super+L | Bloquear |
| Impr Pant | Captura en la carpeta Imágenes (Pictures) |

## Logo: el búho

El símbolo de BravOS es un búho naranja (`tools/owl.svg`). `python3 tools/make_branding.py` genera a partir de él todas las versiones, y aparece en:

- el menú de arranque (tema de GRUB en `grub-theme/`);
- la pantalla de inicio mientras carga el sistema (tema Plymouth en `overlay/usr/share/plymouth/themes/bravos/`);
- el botón de apps de la barra, con el color de acento del tema elegido;
- la pantalla de bloqueo, encima del círculo de desbloqueo;
- el icono del sistema (`bravos`): notificaciones, acceso directo del instalador, "About";
- el instalador (logo, bienvenida y diapositiva);
- neofetch, en ASCII.

## Apariencia, monitoreo y neofetch

Settings › Appearance (todo se aplica al momento, sin cerrar sesión):

- **Theme**: BravOS Dark, BravOS Light, Catppuccin, Nord, Gruvbox, Dracula, Tokyo Night (más alto contraste en Accessibility). Cambia barra, menús, terminal, notificaciones, bordes de ventana, apps GTK, pantalla de bloqueo y fondo.
- **Wallpaper**: el del tema, los 7 incluidos o una imagen propia de la carpeta Imágenes.
- **Accent color from wallpaper**: saca el color más vivo del fondo y lo usa como acento.
- **Bar**: arriba o abajo, flotante o pegada, transparencia.
- **Icons**: Papirus o Adwaita.
- **System info when opening the terminal**: neofetch con el logo de BravOS (activado por defecto).

Monitoreo: la barra muestra CPU, RAM y temperatura (si el equipo tiene sensor). Un clic abre el Monitor del sistema; el clic derecho abre `btop` en la terminal. También está en Settings › System monitor, y en la terminal con `monitor`.

Las paletas son adaptaciones de Catppuccin, Nord, Gruvbox, Dracula y Tokyo Night (proyectos de código abierto con licencia MIT). Los fondos los genera `tools/make_wallpapers.py`. La investigación de diseño está en `docs/design/trends.md`, y el proceso de diseño en la skill `.claude/skills/bravos-product-design`.

Nota: neofetch ya no se mantiene; su sucesor fastfetch no está en Ubuntu 24.04. Cuando BravOS cambie de base, se reemplaza.

## Análisis y depuración: ligereza y seguridad (16/12/2026)

Medido en máquina virtual con la ISO anterior y la nueva.

| | Antes | Después |
| --- | --- | --- |
| ISO | 1 573 MB | 1 256 MB |
| Sistema instalado | 3 113 MB | 2 699 MB |
| RAM al iniciar sesión | 457 MB | 464 MB con widgets (≈420 MB sin ellos) |
| Puertos abiertos | 1 (impresión, solo local) | 0 |
| Paquetes sin actualizar | 54 (de la instalación base) | 0 |

Ligereza:
- Fuera las cabeceras del núcleo (110 MB), el firmware de centros de datos y de chips ARM (≈235 MB), los temas de iconos que no se usan, la documentación (se conservan las licencias) y las traducciones de idiomas que BravOS no ofrece. La regla está en `bravos-slim`, así que también se aplica a las actualizaciones.
- El agente de contraseñas era una app GTK 2 que obligaba a tener siempre arrancada la capa X11 (Xwayland, 64 MB). Se cambió por `policykit-1-gnome`: ahora Xwayland solo arranca si se abre una app X11.
- Desactivados: servidor OpenVPN, espera de red al arrancar, noticias y anuncios de Ubuntu Pro, indexador de archivos (Tracker). La impresión arranca solo cuando se usa.

Seguridad:
- **Actualizaciones:** 54 paquetes de la instalación base se quedaban en su versión de abril de 2024, sin parches de seguridad, porque la compilación nunca actualizaba lo ya instalado. Ahora cada compilación instala todas las actualizaciones.
- **AppArmor:** el núcleo lo tenía, pero faltaba el paquete y no había perfiles. Ahora se instala (en el USB en vivo Ubuntu no lo carga, por diseño).
- **Claves de los repositorios:** las de Brave y Waydroid se descargan solo por HTTPS (TLS 1.2 o más), se comprueba que son claves y se registra su huella. Si `etc/bravos/trusted-keys` tiene la huella, cualquier otra se rechaza. **Pendiente antes de publicar:** rellenar las dos huellas comprobándolas con las que publican Brave y Waydroid (desde aquí no se puede, sus servidores están bloqueados).
- **Ajustes de apariencia:** los scripts ya no ejecutan el archivo de ajustes del usuario, solo leen valores conocidos (un valor roto o malicioso vuelve al de defecto).
- **Núcleo y red:** endurecimiento en `sysctl` (sin kexec, sin redirecciones ICMP, filtro de rutas falsas).
- **Revisado sin problemas:** no hay servidor SSH, Avahi, cups-browsed ni informes de fallos. Las acciones de administrador pasan por `pkexec` con contraseña, y ningún script de root lee archivos del usuario. La única regla de polkit (zona horaria) exige usuario local, activo y administrador.
- `shellcheck` sobre los 32 scripts: sin errores; avisos de estilo corregidos.

A vigilar: en una de cuatro arrancadas de prueba, la máquina virtual se quedó parada antes de la sesión; no se repitió en las tres siguientes. El sistema instalado con AppArmor y la ISO con todas las actualizaciones necesitan una instalación completa de prueba.

## Pruebas del resto de requisitos (15/12/2026, máquina virtual)

Probado y funcionando: micrófono (entrada, silenciar, grabar), teclas multimedia, cambio de resolución, zoom de pantalla, fondo propio, iconos Adwaita, instalar un .deb desde Archivos, instalar una app de los repositorios de Ubuntu desde la Tienda, actualizaciones automáticas (simulación), impresión (impresora PDF por CUPS), copia de seguridad cifrada y restauración, VPN WireGuard, firmware (fwupd detecta dispositivos), instalación en UEFI con Secure Boot y disco cifrado, arranque del sistema instalado con una sola contraseña.

Errores encontrados y corregidos:
- **Cifrado de disco:** no funcionaba. Faltaba `cryptsetup`, faltaba el paso que mete la clave en el initramfs, y el script de Ubuntu ignora esa clave si no se autoriza (`KEYFILE_PATTERN`, opción `initramfs` en crypttab). El sistema instalado acababa en la consola de emergencia.
- **Menú de arranque instalado sin búho:** el instalador no escribe sus valores de GRUB si `/etc/default/grub` ya existe (en Ubuntu siempre existe). Ahora van en `/etc/default/grub.d/bravos.cfg`.
- **Atajo Super:** labwc 0.7.1 no tiene la opción `onRelease`, así que la tecla Super sola abría el menú y bloqueaba todos los atajos Super + tecla. El menú de apps pasa a Super+A y Alt+F1.
- **Modo oscuro en Archivos, Tienda y demás apps GTK 4:** no lo recibían porque el portal no estaba configurado para labwc. Añadido `labwc-portals.conf`, que también fija la compartición de pantalla para videollamadas.
- **Copias de seguridad:** necesitaban `gvfs-backends`, que no estaba instalado.
- **Pantallas:** la resolución, posición y escala se perdían al reiniciar. Ahora `bravos-displays` las guarda al cerrar Pantallas y las restaura al iniciar sesión.
- **Pantalla bloqueada durante la instalación:** el bloqueo automático salta a mitad de la instalación. Ahora se pausa mientras el instalador está abierto.
- **Texto de ayuda de los botones de la barra:** waybar 0.9.24 mostraba el icono en vez del texto.
- **Archivos .deb:** ahora se abren siempre con la Tienda, y el inicio de sesión ya no muestra "Welcome to Ubuntu".

Las correcciones del cifrado y del menú de arranque en `bravos-postinstall` se comprobaron aplicándolas a mano sobre el sistema instalado. La pausa del bloqueo durante la instalación y el `.hushlogin` aún no se han probado. Falta repetir una instalación completa con la ISO reconstruida.

Sin probar (necesitan hardware real o Internet sin restricciones): Brave, Flathub, Android (Waydroid), batería, brillo, segundo monitor físico, temperatura, Bluetooth con un dispositivo, tiempo de arranque real.

## Pruebas de apariencia (15/12/2026, máquina virtual)

Funciona: temas (BravOS Dark, Gruvbox, Catppuccin), barra flotante arriba/abajo con transparencia, acento desde el fondo, CPU/RAM en la barra con clic al Monitor del sistema, neofetch al abrir la terminal, pantalla de bloqueo con los colores del tema. Arreglados en esta ronda: el menú Appearance salía vacío y el bloqueo de pantalla entraba en un bucle (error de la entrega del 14/12). La temperatura no se pudo probar (la máquina virtual no tiene sensor).

## Estado de las pruebas (14/12/2026, máquina virtual)

Probado el 14/12/2026 con la imagen BravOS: el sistema arranca en inglés; el cambio a
español desde Settings → Language traduce ajustes, barra y menús tras cerrar sesión; el
cambio de teclado a español se aplica al momento (escribe "ñ"); el menú de arranque muestra
las tres opciones en inglés.

### Pruebas anteriores (11/12/2026)

Probado y funcionando: arranque hasta el escritorio, barra, lanzador de apps, menú de
ajustes, Wi‑Fi WPA2 con contraseña desde la barra, búsqueda Bluetooth, volumen y
mezclador, menú de energía, red por cable, terminal (Ctrl+Alt+T), instalar una app Linux
desde la terminal y desde la tienda (catálogo de Ubuntu), y que las apps web de Brave
aparezcan en el lanzador.

Probado también: arranque desde USB con BIOS y con UEFI + Secure Boot, y persistencia
(un archivo creado sigue ahí tras reiniciar).

Pendiente de probar con Internet sin restricciones: Brave, Flathub y apps Android (el entorno de
pruebas bloqueaba sus servidores; el sistema los configura solo en el primer arranque
con Internet). También emparejar Bluetooth real, brillo, batería y suspensión (necesitan
un portátil real) y el instalador en disco (fase 2).

Nota: en máquinas virtuales sin GPU el sistema usa renderizado por software automáticamente.

## Autor

**Nicolas Cruz**
- LinkedIn: https://www.linkedin.com/in/nicolas-cruz00
- GitHub: https://github.com/NicolasCruz0/BravOS
