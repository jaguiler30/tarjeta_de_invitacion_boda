# Invitación de boda · Jhon & Tatiana

Tarjeta web en estilo papel recortado (azul y crema). Se abre con una cámara que "dispara" y saca una foto con el nombre del invitado.

## Secciones
1. Intro: cámara + foto con el nombre del invitado y sus cupos (también arranca la música)
2. Portada: nombres, cámara y disco "Clic aquí" para la canción
3. Fecha: polaroid, sobre con la fecha y cuenta regresiva
4. Ceremonia y recepción, con botón de ubicación
5. Itinerario
6. ¡Captura nuestro día! (QR del álbum compartido)
7. Código de vestimenta
8. Lluvia de sobres
9. Confirmación por WhatsApp (formulario)

## Enlace personalizado por invitado
Agrega `invitado` y `cupos` al final del enlace:

```
https://TU-USUARIO.github.io/tarjeta_de_invitacion_boda/?invitado=Jorge%20Ospina%20y%20Esposa&cupos=2
```
Los espacios se escriben como `%20`. Sin esos datos, la tarjeta dice "Querido invitado".

## Dónde cambiar los datos
Al inicio del `<script>` en `index.html` está el objeto `CONFIG`: fecha, fecha límite para confirmar, canción, enlace del mapa, número de WhatsApp y enlace del álbum (para el QR).

## Enlaces por invitado (con su nombre en el link y en la vista previa de WhatsApp)
1. Escribe la lista en `herramientas/invitados.csv` (una línea por invitado: `nombre;cupos`).
2. Desde la carpeta del proyecto, en PowerShell: `powershell -ExecutionPolicy Bypass -File herramientas\generar_invitados.ps1`
3. Se crea la carpeta `i/` con una página por invitado y `herramientas/enlaces.txt` con los enlaces.
4. `git add -A`, `git commit`, `git push`.

Ejemplo de enlace: `https://jaguiler30.github.io/tarjeta_de_invitacion_boda/i/jorge-ospina-y-esposa/`
