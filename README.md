# System Panel

Plasmoide para KDE Plasma 6 que abre un panel de control a pantalla completa: menú de aplicaciones, ajustes rápidos y monitor del sistema. Toma los colores, los iconos y la fuente del tema que tengas puesto.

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

## Instalar

```bash
./instalar.sh
```

Guarda una copia de la versión anterior, conserva tu configuración y la carpeta `.git` si existe y reinicia Plasma. Para regresar a la versión anterior, usa `./volver.sh`.

Si es la primera vez: clic derecho en el panel, **Añadir o gestionar elementos gráficos**, y busca *System Panel*.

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
| `prototipo/` | Prototipo HTML original |

Requiere Plasma 6. Licencia LGPL-2.0-or-later.
