![Panel de Snipdeck](panel.png)

# Snipdeck

Panel de captura para Omarchy con Omasnap instalado. El temporizador oculta el panel y espera antes de iniciar la selección. En desplazamiento, abre el editor desde la vista previa. Al desactivar la anotación previa se aplican las preferencias de guardado y copia de Omasnap.

| Atajo | Acción |
|---|---|
| 1–5 | Inteligente, región, ventana, pantalla o desplazamiento |
| T | Alternar entre captura inmediata y espera de 3, 5 o 10 segundos |
| E | Alternar la edición previa |
| Espacio | Capturar |
| Ctrl+V | Editar una imagen del portapapeles |
| ? | Mostrar u ocultar atajos |
| Q | Salir |

Ejecuta `bin/test` para compilar y probar con Qt 6 y CMake. Instala con `cmake --install build --prefix ~/.local`.

## Barra de Omarchy

El widget `jonaprieto.snipdeck` abre el historial con clic izquierdo y el panel de captura con clic derecho. Lee los PNG guardados en `~/Pictures/Screenshots` o en `OMASNAP_SCREENSHOT_DIR`. Desplázate para ver más. Abre una miniatura con el visor predeterminado, edítala con Omasnap o copia su contenido con wl-copy. Los recortes que solo se copiaron al portapapeles no aparecen en el historial.

Los iconos de cada fila permiten editar, copiar, abrir y mover a la papelera. Confirma con el segundo botón de papelera o cancela con ×. Para recuperar una captura, abre la papelera del gestor de archivos. Esta acción requiere `gio`.

## Edición y envío

Activa «Editar al capturar» en la barra o pulsa E en el panel. La opción está activa inicialmente y se guarda en `~/.config/snipdeck-edit-first`. Los comandos `snipdeck --quick smart` y `snipdeck --quick fullscreen` siguen esa preferencia. Se usan para Impr Pant, Super+Ctrl+Alt+C y los atajos de MacMode ⌘⇧3 y ⌘⇧4. Los atajos de solo copia omiten el editor. Las capturas con desplazamiento se editan desde la vista previa.

Arrastra una miniatura del historial hacia una aplicación que acepte archivos PNG. Se comparte el archivo guardado completo. Haz clic para abrirlo.
