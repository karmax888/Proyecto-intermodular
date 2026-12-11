# Proyecto Intermodular ASIR — RA3: Implementación y Despliegue

**Proyecto:** Infraestructura completa de TI para el estudio de videojuegos **CreviPlay**  
**Fase:** Fase 3 — Desarrollo del portal web, despliegue de contenedores Docker y verificación de servicios

---

## 1. Resumen de la implementación

Siguiendo la arquitectura definida en el RA2, se ha implementado la infraestructura completa como código (*Infrastructure as Code*) mediante **Docker Compose**, junto con el portal web corporativo de **CreviPlay** desarrollado a medida en **HTML5 y CSS3**.

La estructura desplegada dentro del directorio `infra/` incluye:

* `infra/docker-compose.yml`: orquestación de los 7 servicios, 3 redes virtuales segmentadas y 4 volúmenes persistentes.
* `infra/.env.example`: plantilla pública de variables de entorno (el archivo `.env` con credenciales reales permanece excluido en `.gitignore`).
* `infra/web/`: código fuente HTML5 y CSS3 del portal corporativo (`index.html` y `css/styles.css`).
* `infra/nginx/default.conf`: configuración del proxy inverso y *Virtual Hosts* HTTP.
* `infra/db/init.sql`: script de inicialización automática de bases de datos, usuarios con mínimo privilegio y esquema relacional.
* `infra/dns/`: configuración de **BIND9** con zona directa (`creviplay.local`) e inversa (`172.20.30.0/24`).

---

## 2. Implementación del portal web corporativo (`infra/web/`)

En lugar de utilizar un CMS pesado, se ha maquetado un portal ligero propio en **HTML5 semántico** y **CSS3 moderno** (Flexbox, CSS Grid y *media queries* para diseño *responsive*), servido por el contenedor `creviplay-web` (`php:8.2-apache`) detrás del proxy inverso Nginx.

Secciones implementadas:
* **Portada (*Hero*):** presentación del estudio y accesos directos al catálogo y al *devlog*.
* **Catálogo de videojuegos (`RF-001`):** tarjetas *responsive* con estado del proyecto (*Disponible*, *En desarrollo*, *Beta cerrada*) y enlaces a plataformas externas (Steam / itch.io).
* **Devlog del estudio (`RF-002`):** listado cronológico de actualizaciones técnicas y notas de desarrollo.
* **Formulario de contacto (`RN-003`):** campos validados con casilla obligatoria de consentimiento RGPD/LOPDGDD.

---

## 3. Despliegue de la infraestructura con Docker Compose

### 3.1. Segmentación de redes y direccionamiento estático

Se han creado tres redes `bridge` aisladas en `infra/docker-compose.yml`:

| Red Docker | Subred | Aislamiento | IPs estáticas asignadas |
| :--- | :--- | :---: | :--- |
| `net_frontend` | `172.20.10.0/24` | No | `creviplay-proxy` (`172.20.10.10`) |
| `net_backend` | `172.20.20.0/24` | `internal: true` | Red exclusiva para tráfico hacia `creviplay-db` |
| `net_interna` | `172.20.30.0/24` | No | `creviplay-proxy` (`172.20.30.10`), `creviplay-dns` (`172.20.30.20`), `creviplay-sftp` (`172.20.30.30`) |

### 3.2. Preparación del entorno y arranque

1. Creación del archivo local de credenciales a partir de la plantilla (verificando mediante `git status` que `.gitignore` impide su subida al repositorio):
   ```bash
   cp infra/.env.example infra/.env
   ```
2. Despliegue en segundo plano y comprobación de estado:
   ```bash
   cd infra
   docker compose up -d
   docker compose ps
   ```

---

## 4. Configuración de servicios clave

### 4.1. Proxy inverso Nginx (`infra/nginx/default.conf`)
Centraliza el tráfico entrante por los puertos `80` y `443` y enruta las peticiones según el nombre de dominio (*Virtual Host*):
* `www.creviplay.local` / `localhost` → `http://creviplay-web:80`
* `git.creviplay.local` → `http://creviplay-git:3000` (con `client_max_body_size 512M` para repositorios con assets)
* `status.creviplay.local` → `http://creviplay-monitor:3001` (con soporte WebSockets para Uptime Kuma)

### 4.2. Base de datos MariaDB (`infra/db/init.sql`)
En el primer arranque del contenedor `creviplay-db`, MariaDB ejecuta automáticamente `init.sql`, creando:
* Dos bases de datos independientes con codificación `utf8mb4`: `creviplay_web` y `creviplay_gitea`.
* Dos cuentas dedicadas (`web_user` y `gitea_user`) con permisos restringidos exclusivamente a su respectiva base de datos.
* Las cuatro tablas del modelo lógico de `creviplay_web`: `usuarios`, `videojuegos`, `devlog_posts` (con claves foráneas `fk_devlog_autor` y `fk_devlog_juego`) y `mensajes_contacto`.

### 4.3. Servidor DNS interno BIND9 (`infra/dns/`)
Configurado como servidor maestro para `creviplay.local` y su zona inversa `30.20.172.in-addr.arpa`, con reenviadores externos (`1.1.1.1` y `8.8.8.8`) para consultas hacia Internet.

---

## 5. Pruebas de verificación y resolución de incidencias

### 5.1. Matriz de verificación funcional

| Prueba | Comando / Acción | Resultado esperado | Estado |
| :--- | :--- | :--- | :---: |
| Estado de contenedores | `docker compose ps` | Los 7 contenedores en estado `Up` (`creviplay-monitor` `healthy`) | Superada |
| Acceso web vía proxy | Navegador en `http://localhost` | Carga correcta del portal HTML5/CSS3 de CreviPlay | Superada |
| Resolución DNS directa | `nslookup www.creviplay.local 127.0.0.1` | Respuesta `172.20.10.10` desde `creviplay-dns` | Superada |
| Inicialización de BD | `docker exec creviplay-db mariadb -u root -p... -e "SHOW DATABASES; USE creviplay_web; SHOW TABLES;"` | Existencia de `creviplay_web`, `creviplay_gitea` y las 4 tablas | Superada |
| Protección de secretos | `git status` tras crear `infra/.env` | Archivo `.env` ignorado por Git | Superada |

### 5.2. Incidencias resueltas durante el despliegue

1. **Habilitación de virtualización en entorno Windows (WSL 2):** durante la puesta en marcha de Docker Desktop en el equipo de laboratorio se activaron las características `VirtualMachinePlatform` y `Microsoft-Windows-Subsystem-Linux` mediante PowerShell con privilegios de administrador y reinicio del sistema.
2. **Error de validación YAML en `docker-compose.yml`:** al añadir el servicio `creviplay-dns`, una indentación incorrecta generó el error `additional properties 'creviplay-dns' not allowed`. Se corrigió la alineación de bloques bajo `services:`, validando y levantando los 7 contenedores sin errores.