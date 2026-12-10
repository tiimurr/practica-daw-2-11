# Práctica 2.4 – Despliegue de WordPress en AWS EC2

**Alumno:** Timur Asecov  
**Ciclo:** DAW 2

Este documento reúne las evidencias de la **Parte A**, ordenadas según la práctica. Cada captura incluye una breve explicación de lo que demuestra.

---

## 1. Preparación de AWS

### Evidencia 1. Instancia EC2 e IP pública

![Resumen de la instancia EC2](imagenes/captura_01.png)

Se muestra el resumen de la instancia EC2 utilizada para el despliegue, con sus datos de red y la dirección IP pública.

### Evidencia 2. Reglas del grupo de seguridad

![Reglas del grupo de seguridad](imagenes/captura_02.png)

Se muestran las reglas de entrada que permiten el tráfico SSH (puerto 22), HTTP (puerto 80) y HTTPS (puerto 443).

---

## 2. A3 – Configuración del certificado y HTTPS

### Evidencia 3. Certificado y redirección HTTP a HTTPS

![Comprobaciones de HTTPS desde terminal](imagenes/captura_03.png)

En la terminal se comprueba el certificado mediante OpenSSL, incluido el SAN con la IP del servidor, y se verifica la redirección permanente de HTTP a HTTPS mediante una respuesta `301 Moved Permanently`.

### Evidencia 4. Aviso del certificado autofirmado en el navegador

![Aviso del certificado autofirmado](imagenes/captura_04.png)

El navegador muestra el aviso esperado al acceder al sitio con un certificado autofirmado. La conexión utiliza HTTPS, pero el certificado no está firmado por una autoridad reconocida por el navegador.

---

## 3. A4 y A5 – Despliegue de WordPress

### Evidencia 5. Reglas de seguridad y permisos de `wp-config.php`

![Reglas htaccess y permisos de wp-config.php](imagenes/captura_05.png)

Se muestran las reglas de `.htaccess` y los permisos aplicados a `wp-config.php`, que restringen el acceso al archivo de configuración y a las zonas de administración.

### Evidencia 6. Listado de WordPress y permisos de `wp-config.php`

![Listado de WordPress y permisos](imagenes/captura_06.png)

Se muestra el contenido de `/var/www/html` y el listado de `wp-config.php`. El archivo pertenece al usuario y grupo `www-data` y tiene permisos `640` (`-rw-r-----`).

### Evidencia 7. Segunda ejecución del script y comprobación de WordPress

![Segunda ejecución y comprobación HTTP](imagenes/captura_10.png)

Se vuelve a ejecutar `deploy_wordpress_root_directory.sh` y, a continuación, se comprueba el acceso al sitio con `curl -k -I`. La respuesta `HTTP/1.1 200 OK` confirma que WordPress sigue respondiendo después de repetir el despliegue.

---

## 4. A6 – Seguridad mediante `.htaccess`

### Evidencia 8. Acceso denegado a `wp-config.php`

![Respuesta 403 al solicitar wp-config.php](imagenes/captura_07.png)

Se realiza una petición con `curl` a `wp-config.php` y el servidor responde `403 Forbidden`. Esto demuestra que el archivo de configuración no se puede consultar directamente mediante HTTP.

> **Prueba pendiente de A6:** el enunciado también solicita una captura del error `403 Forbidden` al acceder a `wp-login.php` desde una IP distinta de la autorizada. Esa captura no aparece en el DOCX recibido.

---

## 5. A7 – Instalación y contenido de WordPress

### Evidencia 9. Escritorio de administración de WordPress

![Escritorio de administración](imagenes/captura_08.png)

Se muestra el escritorio de administración de WordPress después de completar la instalación.

### Evidencia 10. Entrada publicada

![Entrada publicada en WordPress](imagenes/captura_09.png)

Se muestra una entrada publicada en WordPress, con su contenido y la dirección permanente visible en el navegador.

---

## 6. Comprobación final de evidencias de la Parte A

| Apartado | Evidencia solicitada | Estado |
|---|---|---|
| Preparación | Instancia EC2, grupo de seguridad e IP elástica asociada | Incluida |
| A3 | Salida de `openssl s_client` con el SAN de la IP | Incluida |
| A3 | Certificado en el navegador | Incluida |
| A3 | `curl -I http://TU_IP` con redirección `301` | Incluida |
| A4/A5 | `ls -l /var/www/html` y listado de `wp-config.php` | Incluida |
| A4/A5 | Segunda ejecución del script sin errores | Incluida |
| A6 | `curl -I` sobre `wp-config.php` con respuesta `403` | Incluida |
| A6 | Captura del `403` de `wp-login.php` desde otra IP | **Pendiente** |
| A7 | Captura de una entrada con enlace permanente | Incluida |

