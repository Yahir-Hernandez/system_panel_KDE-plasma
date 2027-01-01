# System Panel

Plasmoide para KDE Plasma 6 que abre un panel de control a pantalla completa: menú de aplicaciones, ajustes rápidos y monitor del sistema. Toma los colores, los iconos y la fuente del tema que tengas puesto.

![Ventana completa de System Panel](capturas/ventana.jpg)

**Contenido:** [Qué incluye](#qué-incluye) · [Versiones compatibles](#versiones-compatibles) · [Componentes](#componentes-que-usa) · [Instalar](#instalar) · [Actualizar, regresar y quitar](#actualizar-regresar-y-quitar) · [Problemas frecuentes](#problemas-frecuentes) · [Teclado](#teclado) · [Personalizar](#personalizar) · [Código](#código) · [Publicar](#publicar) · [Licencia](#licencia)

## Qué incluye

- **Aplicaciones:** favoritas, categorías y un buscador por secciones: cuentas y conversiones (Intro copia el resultado), aplicaciones, páginas de Preferencias del sistema, archivos y carpetas. Los archivos salen del índice de KDE; si está apagado, el buscador ofrece encenderlo. Clic derecho para agregar o quitar favoritas.
- **Ajustes rápidos:** Wi-Fi, Bluetooth, No molestar, luz nocturna, mantener activo, perfil de energía, volumen y brillo. Clic derecho en una tarjeta abre su página en Preferencias del sistema, y la flecha abre el ajuste completo ahí mismo. La flecha del volumen cambia la salida (bocinas, audífonos) y ajusta el volumen de cada aplicación.
- **Más ajustes:** la segunda pestaña de ajustes rápidos. Redes, sonido, pantalla, notificaciones, portapapeles, discos, cajas fuertes, KDE Connect y otros, con los mismos controles que la bandeja de KDE y sin salir de la ventana.
- **Música:** portada, avance y controles de lo que suene en cualquier reproductor o navegador compatible con MPRIS.
- **Monitor del sistema:** CPU con temperatura, memoria, GPU (si el equipo la reporta), discos, batería y tráfico de red del último minuto. Un clic en CPU, memoria o GPU muestra las aplicaciones que más consumen y permite cerrarlas.
- **Bandeja en el panel:** junto al icono salen el portapapeles, las notificaciones con su contador, los ajustes activos (No molestar, mantener activo, luz nocturna, perfil de energía, Bluetooth, batería, Wi-Fi, brillo y volumen) y los iconos de las aplicaciones abiertas. Un clic en cualquiera abre su propia ventana pequeña, como en KDE; el icono principal abre la ventana completa. La rueda del ratón sobre el volumen o el brillo los sube y baja, y el clic central hace lo mismo que en KDE: silenciar, modo avión, apagar el Bluetooth, No molestar, mantener activo (batería) y pausar la luz nocturna (brillo; si no está configurada, abre su página). Un punto en el icono indica que el equipo se mantiene activo o que la luz nocturna está en pausa. Con esto puedes quitar la bandeja de KDE; en las aplicaciones, clic izquierdo las abre y clic derecho muestra su menú.
- **Isla dinámica:** una ventana pequeña pegada al panel que avisa al cambiar de canción, de red Wi-Fi o de Bluetooth, al conectar el cargador o un USB, con batería baja y cuando una aplicación usa el micrófono. Con el cursor encima, o sobre el icono de System Panel, crece y muestra los controles de música, Wi-Fi, Bluetooth y volumen. No sale con No molestar encendido.
- **Barra superior:** usuario, hora, fecha, Preferencias y el menú de energía y sesión.

Cada control aparece solo si el equipo lo tiene. Los sensores se leen únicamente con el panel abierto.

![Isla dinámica sobre el panel](capturas/isla.jpg)

## Versiones compatibles

| Parte | Mínima | Probado en |
|---|---|---|
| KDE Plasma | 6.4 | 6.4.5, 6.7.5 y 6.8.4 |
| KDE Frameworks | 6.14 | 6.17, 6.29 y 6.33 |
| Qt y QML (Qt Quick) | 6.8 | 6.9.2, 6.11.2 y 6.12.1 |

- La mínima la marca Plasma 6.4: desde ahí existen los componentes de QML que usa el plasmoide. Las mínimas de Frameworks y Qt son las que pide el propio Plasma 6.4.
- Cada versión de Plasma se probó con las de Frameworks y Qt de la misma posición: 6.4.5 con 6.17 y 6.9.2, y así las demás.
- En una versión anterior a la 6.4, Plasma muestra un aviso de que hay que actualizarlo en lugar del plasmoide. No funciona en Plasma 5.
- Está hecho solo con QML y JavaScript: no se compila nada y sirve en cualquier arquitectura.

Para ver tus versiones abre **Preferencias del sistema → Acerca de este sistema**, o en una terminal:

```bash
plasmashell --version   # Plasma
kinfo                   # Plasma, Frameworks y Qt, junto con el equipo (viene con kinfocenter)
```

## Componentes que usa

La ventana, el menú de aplicaciones, la música, las notificaciones y el menú de sesión usan solo `plasma-workspace` y lo que él mismo instala, así que están en cualquier Plasma. Lo demás depende de estos paquetes, que una instalación completa ya trae; si falta uno, desaparece ese control y el resto sigue funcionando. Los nombres de los paquetes son los de Ubuntu y Debian; en KDE neon y otras distribuciones pueden cambiar.

| Para | Paquete |
|---|---|
| Volumen, salidas de sonido y volumen por aplicación | `plasma-pa` |
| Wi-Fi | `plasma-nm` |
| Bluetooth | `bluedevil` |
| Batería, perfil de energía, brillo y mantener activo | `powerdevil` |
| Monitor del sistema y aplicaciones que más consumen | `ksystemstats` |
| Conversión de unidades y monedas en el buscador | `plasma-runners-addons` |
| Búsqueda de archivos | `baloo6` |

La lista de aplicaciones que más consumen necesita además que la sesión de Plasma corra con systemd, que es lo normal en KDE neon, Ubuntu, Fedora y Arch.

## Instalar

No hace falta `sudo`: se instala solo para tu usuario, en `~/.local/share/plasma/plasmoids/com.github.yahir.systempanel`.

### Desde git

```bash
git clone https://github.com/Yahir-Hernandez/system_panel_KDE-plasma.git
cd system_panel_KDE-plasma
./instalar.sh
```

`instalar.sh` guarda una copia de la versión anterior, conserva tu configuración y la carpeta `.git` si existe, y reinicia Plasma.

### Desde un archivo `.plasmoid`

```bash
kpackagetool6 --type Plasma/Applet --install system-panel-VERSIÓN.plasmoid
```

También se puede desde el escritorio: clic derecho en el panel, **Añadir o gestionar elementos gráficos**, **Obtener nuevos elementos gráficos**, **Instalar elemento gráfico desde un archivo local**.

### Ponerlo en el panel

La primera vez: clic derecho en el panel, **Añadir o gestionar elementos gráficos**, busca *System Panel* y arrástralo al panel.

## Actualizar, regresar y quitar

| Acción | Con git | Con el archivo `.plasmoid` |
|---|---|---|
| Actualizar | `git pull && ./instalar.sh` | `kpackagetool6 --type Plasma/Applet --upgrade system-panel-VERSIÓN.plasmoid` y reiniciar Plasma |
| Regresar a la versión anterior | `./volver.sh` | `--upgrade` con el archivo anterior |
| Quitar | `kpackagetool6 --type Plasma/Applet --remove com.github.yahir.systempanel` | El mismo comando |

Para reiniciar Plasma sin cerrar sesión: `systemctl --user restart plasma-plasmashell.service`.

Las copias que hace `instalar.sh` quedan en `~/.local/state/system-panel`.

## Problemas frecuentes

- **Falta un control, como el Wi-Fi o el brillo:** el equipo no lo tiene o falta su paquete; revisa [Componentes](#componentes-que-usa).
- **Sigue saliendo la versión anterior:** reinicia Plasma con el comando de arriba.
- **El buscador no encuentra archivos:** enciende el índice desde el aviso del mismo buscador, o en **Preferencias del sistema → Búsqueda de archivos**.
- **Plasma 6.4 o 6.5 se cierra al abrir el detalle de CPU o memoria en una máquina virtual sin tarjeta gráfica:** es un fallo de esas versiones de Plasma, corregido en la 6.6.
- **Otra cosa:** avisa en [Issues](https://github.com/Yahir-Hernandez/system_panel_KDE-plasma/issues) con tus versiones y lo que muestre `journalctl --user -b -t plasmashell | grep systempanel`.

## Teclado

| Tecla | Acción |
|---|---|
| Cualquier letra | Busca |
| Flechas | Eligen un resultado; sin buscar, la flecha abajo pasa a la cuadrícula |
| Intro | Abre lo seleccionado |
| Escape | Cierra el menú o el ajuste abierto, luego la búsqueda y luego el panel |

## Personalizar

Clic derecho en el icono, **Configurar System Panel**:

- **Ventana:** icono del panel, tamaño y columnas de las aplicaciones, lado de los ajustes, opacidad, esquinas, animaciones y qué sale en la barra superior.
- **Ajustes rápidos:** qué botones, deslizadores y páginas de «Más ajustes» se ven y en qué orden, y si sale la música.
- **Monitor del sistema:** qué medidores se ven y cada cuánto se actualizan.
- **Isla dinámica:** qué cambios avisa, desde qué porcentaje la batería es baja, cuántos segundos, en qué lugar y si se abre al pasar el cursor.
- **Iconos del panel:** tamaño, separación, orden de los ajustes y aplicaciones visibles.

Cada página tiene **Restaurar valores**. El atajo de teclado se pone en la página de atajos.

## Código

| Archivo | Contenido |
|---|---|
| `contents/ui/main.qml` | Icono del panel y bandeja |
| `contents/ui/Controls.qml` | Estado de los ajustes, compartido por la ventana y la bandeja |
| `contents/ui/AppTray.qml`, `AppMenu.qml` | Iconos de aplicaciones abiertas y sus menús |
| `contents/ui/TrayPopup.qml` | Ventana pequeña del portapapeles y las notificaciones |
| `contents/ui/Island.qml` | Isla dinámica |
| `contents/ui/Dashboard.qml` | Ventana completa y distribución |
| `contents/ui/AppLauncher.qml` | Menú de aplicaciones |
| `contents/ui/QuickSettings.qml` | Ajustes rápidos |
| `contents/ui/KdePages.qml`, `SettingPage.qml` | Ajustes de KDE que se abren dentro de la ventana |
| `contents/ui/controls/MediaCard.qml` | Reproductor de música |
| `contents/ui/SystemMonitor.qml` | Monitor del sistema |
| `contents/ui/Config*.qml` | Páginas de configuración |
| `contents/ui/controls/` | Un archivo por control; si falta un componente de Plasma, solo desaparece ese control |
| `po/` | Traducciones; `po/actualizar.sh` las regenera |
| `capturas/` | Imágenes de este documento |
| `prototipo/` | Prototipo HTML original |

## Publicar

`./empaquetar.sh` crea `system-panel-VERSIÓN.plasmoid`, el archivo que se sube a KDE Store. Antes hay que subir el número de versión en `metadata.json`.

## Licencia

LGPL 2.0 o posterior; el texto está en [LICENSE](LICENSE).
