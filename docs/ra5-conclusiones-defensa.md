# Proyecto Intermodular ASIR — Fase 5: Conclusiones y Defensa

**Proyecto:** Infraestructura completa de TI para el estudio de videojuegos **CreviPlay**  
**Fase:** Fase 5 — Cierre del proyecto, valoración de resultados, mejoras futuras y guion de exposición

---

## 1. Valoración del cumplimiento de objetivos

El proyecto ha alcanzado el 100 % de los objetivos técnicos y documentales planteados en la fase inicial, integrando los conocimientos de los módulos de 2.º de ASIR (**ASGBD**, **ASO**, **IAW**, **Servicios de Red e Internet** y **Seguridad y Alta Disponibilidad**):

| Área / Requisito | Solución implementada | Grado de cumplimiento |
| :--- | :--- | :---: |
| **Infraestructura como código** | Orquestación de 7 servicios en `infra/docker-compose.yml` con redes y volúmenes declarativos | Completado |
| **Portal web corporativo** | Web HTML5/CSS3 *responsive* servida por PHP/Apache tras proxy inverso Nginx | Completado |
| **Gestión de datos y código** | MariaDB con inicialización automática (`init.sql`), cuentas de mínimo privilegio y Gitea interno | Completado |
| **Resolución de nombres y archivos** | Servidor DNS maestro BIND9 (`creviplay.local` y zona inversa) y servidor SFTP aislado | Completado |
| **Seguridad y continuidad** | Red `net_backend` interna (`internal: true`), protección de secretos (`.gitignore`), guía de *hardening* y `scripts/backup.sh` con rotación de 7 días | Completado |
| **Monitorización y documentación** | Panel Uptime Kuma operativo y documentación técnica publicada automáticamente con MkDocs y GitHub Actions | Completado |

---

## 2. Principales dificultades resueltas

Durante el desarrollo y el despliegue real en laboratorio surgieron incidencias representativas de un entorno de administración de sistemas que se resolvieron de forma metódica:

1. **Habilitación de virtualización en Windows (WSL 2):** Docker Desktop requirió activar `VirtualMachinePlatform` y `Microsoft-Windows-Subsystem-Linux` desde PowerShell con elevación de privilegios y reiniciar el equipo anfitrión.
2. **Validación YAML en Docker Compose:** un fallo de indentación al incorporar el servicio `creviplay-dns` produjo el error `additional properties 'creviplay-dns' not allowed`; se corrigió la jerarquía bajo `services:` y se validó el arranque de los 7 contenedores.
3. **Proxy inverso sin puertos en escucha (`ERR_EMPTY_RESPONSE`):** al depurar desde el propio contenedor (`wget http://127.0.0.1`) se detectó que `infra/nginx/default.conf` no se había guardado con los bloques `server`. Tras guardar la configuración, validar con `nginx -t` y reiniciar el proxy, los tres *Virtual Hosts* (`www`, `git` y `status`) respondieron correctamente.
4. **Publicación continua de documentación:** se configuró un *workflow* en `.github/workflows/ci.yml` con MkDocs Material para automatizar el despliegue en GitHub Pages en cada `push` a `main`.

---

## 3. Líneas de mejora futura

Con el entorno base estable y reproducible, el proyecto está preparado para evolucionar en una segunda iteración hacia un entorno de producción avanzado:

* **Cifrado extremo a extremo (HTTPS):** incorporar certificados TLS automáticos mediante **Let's Encrypt / Certbot** (o una CA interna para `.local`) con redirección forzada de HTTP a HTTPS en Nginx.
* **Acceso remoto seguro mediante VPN:** desplegar **WireGuard** para que el equipo de CreviPlay acceda a `git.creviplay.local`, `status.creviplay.local` y SFTP desde fuera de la oficina sin exponer esos servicios a Internet.
* **Copias de seguridad 3-2-1 externas:** ampliar `scripts/backup.sh` con **Rclone** o **BorgBackup** para cifrar y replicar los backups diarios en un almacenamiento en la nube (S3 / Backblaze B2).
* **Integración continua (CI/CD) del portal web:** añadir *pipelines* en Gitea Actions o GitHub Actions que validen el código y actualicen el contenedor web automáticamente.
* **Escalabilidad y alta disponibilidad:** migrar la pila de Docker Compose a un clúster **Docker Swarm** o **k3s** con balanceo de carga y réplica de base de datos.

---

## 4. Guion cronometrado para la defensa oral (10–12 minutos)

| Bloque | Tiempo estimado | Qué explicar y qué mostrar |
| :--- | :---: | :--- |
| **1. Introducción y contexto (RA1)** | 2 min | Qué es **CreviPlay**, qué problemas resuelve el proyecto (centralización de web, Git, assets y backups) y el enfoque de bajo coste basado en *software* libre. |
| **2. Arquitectura y diseño (RA2)** | 2 min | Mostrar el diagrama de red en GitHub Pages explicando las 3 redes (`net_frontend`, `net_backend` con `internal: true`, `net_interna`) y el modelo de base de datos. |
| **3. Demo en directo (RA3 y RA4)** | 4–5 min | 1) `docker compose ps` (7 contenedores `Up`).<br>2) `nslookup git.creviplay.local 127.0.0.1` (BIND9).<br>3) Abrir en el navegador `www.creviplay.local`, `git.creviplay.local` y `status.creviplay.local` (Uptime Kuma en verde).<br>4) Probar el aislamiento de `creviplay-db` (`internal: true`). |
| **4. Seguridad y automatización** | 1,5 min | Enseñar brevemente `scripts/backup.sh`, el `.gitignore` protegiendo `.env` y el flujo de GitHub Actions que actualiza la documentación. |
| **5. Conclusiones y futuro** | 1,5 min | Comentar las incidencias reales resueltas (Nginx, YAML) y cerrar con las mejoras futuras (HTTPS, WireGuard, backups 3-2-1). |

---

## 5. Preguntas frecuentes de tribunal (preparación rápida)

* **¿Por qué usar un proxy inverso Nginx en lugar de exponer cada contenedor en un puerto distinto?**  
  Centraliza la entrada por los puertos estándar `80/443`, permite enrutar por nombre de dominio (*Virtual Hosts*), facilita añadir TLS/HTTPS en un único punto y reduce la superficie de exposición.
* **¿Cómo garantizas que nadie pueda acceder directamente a MariaDB desde fuera?**  
  El contenedor `creviplay-db` no publica el puerto `3306` al anfitrión y pertenece exclusivamente a `net_backend`, declarada como `internal: true`, lo que bloquea cualquier enrutamiento externo.
* **¿Por qué no subes el archivo `.env` al repositorio?**  
  Por seguridad, para evitar fugas de contraseñas en el historial de Git. En su lugar se publica `.env.example` como plantilla reproducible.
* **¿Qué pasa si se borra o se recrea un contenedor?**  
  Los datos críticos (MariaDB, Gitea, SFTP y Uptime Kuma) residen en volúmenes persistentes de Docker, por lo que no se pierden al reiniciar o actualizar las imágenes.