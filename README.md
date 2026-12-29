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

## Instalación

El widget y la aplicación se instalan por separado. Primero la aplicación, que requiere Qt 6 y CMake:

```bash
gh repo clone jonaprieto/omarchy-snipdeck ~/Work/snipdeck
cd ~/Work/snipdeck
bin/test
cmake --install build --prefix ~/.local
```

Después el widget:

```bash
omarchy plugin add https://github.com/jonaprieto/omarchy-snipdeck.git --enable
```

## Barra de Omarchy

El widget `jonaprieto.snipdeck` abre el historial con clic izquierdo y el panel de captura con clic derecho. Lee los PNG guardados en `~/Pictures/Screenshots` o en `OMASNAP_SCREENSHOT_DIR`. Desplázate para ver más. Abre una miniatura con el visor predeterminado, edítala con Omasnap o copia su contenido con wl-copy. Los recortes que solo se copiaron al portapapeles no aparecen en el historial.

Los iconos de cada fila permiten editar, copiar, abrir y mover a la papelera. Confirma con el segundo botón de papelera o cancela con ×. Para recuperar una captura, abre la papelera del gestor de archivos. Esta acción requiere `gio`.

## Edición y envío

Activa «Editar al capturar» en la barra o pulsa E en el panel. La opción está activa inicialmente y se guarda en `~/.config/snipdeck-edit-first`. Los comandos `snipdeck --quick smart` y `snipdeck --quick fullscreen` siguen esa preferencia. Se usan para Impr Pant, Super+Ctrl+Alt+C y los atajos de MacMode ⌘⇧3 y ⌘⇧4. Los atajos de solo copia omiten el editor. Las capturas con desplazamiento se editan desde la vista previa.

Arrastra una miniatura del historial hacia una aplicación que acepte archivos PNG. Se comparte el archivo guardado completo. Haz clic para abrirlo.

## Matemáticas y desenfoque

![Editor de Snipdeck con una fórmula y un área desenfocada](editor.png)

Pulsa **J** o elige **∑**, haz clic en la captura, escribe una expresión como
`x_{1,2} = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}` y pulsa **Enter**.
Puedes editarla con doble clic antes de exportar. Se admite un subconjunto de
LaTeX, con fracciones, raíces, potencias, subíndices y símbolos comunes. Pulsa
**T** para volver al texto normal.

Pulsa **U** o elige la gota y arrastra un rectángulo para desenfocarlo.
Para ocultar datos privados usa el escudo **D**. El desenfoque puede dejar detalles visibles.

Snipdeck 0.4 necesita su propio editor: Omasnap 1.27.0 con los cambios de
`omasnap.patch`. Se instala como `snipdeck-editor` y el paquete original de
Omarchy no cambia:

```bash
git clone --branch v1.27.0 https://github.com/omacom/omasnap.git ~/Work/snipdeck-omasnap
cd ~/Work/snipdeck-omasnap
git apply ~/Work/snipdeck/omasnap.patch
bin/build
install -Dm755 build/omasnap ~/.local/bin/snipdeck-editor
```

Para compartir, arrastra la miniatura o la hora de una captura desde el historial. El panel se aparta durante el arrastre. Desde la vista previa flotante, arrastra la imagen para compartir y usa Mayús al arrastrar para mover la ventana. En el editor pulsa P para fijar la imagen y arrastrarla. El destino debe aceptar archivos o imágenes.
