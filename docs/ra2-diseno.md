# Proyecto Intermodular ASIR — RA2: Diseño de la Infraestructura TI

**Proyecto:** Infraestructura completa de TI para el estudio de videojuegos **CreviPlay**  
**Fase:** Fase 2 — Diseño de arquitectura, redes, contenedores y base de datos

---

## 1. Arquitectura general de la solución

Toda la infraestructura se despliega sobre un único servidor anfitrión **Ubuntu Server** ejecutando **Docker** y **Docker Compose**. Para aislar el tráfico y reducir la superficie de ataque, los servicios se segmentan en tres redes virtuales internas:

* **Red Frontend (`net_frontend`):** Única red expuesta a través del proxy inverso Nginx (puertos `80` y `443`).
* **Red Backend (`net_backend`):** Red interna aislada (`internal: true`) donde reside la base de datos MariaDB; no tiene salida directa a Internet ni es accesible desde el exterior.
* **Red de Gestión e Interna (`net_interna`):** Servicios usados exclusivamente por el equipo de CreviPlay (DNS interno, Gitea, SFTP y monitorización).

### Diagrama de arquitectura

```mermaid
flowchart TB
    Internet["Clientes / Jugadores (Internet)"] -->|HTTP/HTTPS 80/443| UFW["Host Ubuntu Server (UFW + Fail2ban + SSH)"]
    Equipo["Equipo CreviPlay (LAN / Remoto)"] -->|SSH 22 / SFTP 2222 / DNS 53| UFW

    subgraph Host["Servidor Anfitrión Ubuntu Server (Docker Compose)"]
        subgraph NetFront["Red net_frontend (172.20.10.0/24)"]
            Nginx["creviplay-proxy (Nginx SSL/TLS)"]
            Web["creviplay-web (Apache + PHP / Portal + Devlog)"]
        end

        subgraph NetBack["Red net_backend (172.20.20.0/24 - Aislada)"]
            DB[("creviplay-db (MariaDB)")]
        end

        subgraph NetInt["Red net_interna (172.20.30.0/24)"]
            Gitea["creviplay-git (Gitea)"]
            DNS["creviplay-dns (BIND9 - creviplay.local)"]
            SFTP["creviplay-sftp (OpenSSH SFTP)"]
            Mon["creviplay-monitor (Uptime Kuma)"]
        end

        Nginx -->|Proxy inverso| Web
        Nginx -->|Proxy inverso git.creviplay.local| Gitea
        Nginx -->|Proxy inverso status.creviplay.local| Mon
        Web["creviplay-web (HTML5 + CSS3 + PHP / Apache)"]
        Gitea -->|TCP 3306| DB
    end
```

---

## 2. Diseño de red y direccionamiento IP

### 2.1. Segmentación de redes Docker

| Nombre de red | Subred | Puerta de enlace | Aislamiento (`internal`) | Servicios conectados |
| :--- | :--- | :--- | :---: | :--- |
| **`net_frontend`** | `172.20.10.0/24` | `172.20.10.1` | No | `creviplay-proxy`, `creviplay-web` |
| **`net_backend`** | `172.20.20.0/24` | `172.20.20.1` | Sí | `creviplay-web`, `creviplay-git`, `creviplay-db` |
| **`net_interna`** | `172.20.30.0/24` | `172.20.30.1` | No | `creviplay-proxy`, `creviplay-git`, `creviplay-dns`, `creviplay-sftp`, `creviplay-monitor` |

### 2.2. Plan de resolución DNS interno (`creviplay.local`)

El servicio **BIND9** gestionará la zona directa e inversa para el dominio corporativo interno **`creviplay.local`**, permitiendo al equipo acceder a los servicios por nombre sin memorizar IPs:

| Registro DNS | Tipo | Destino | Descripción |
| :--- | :---: | :--- | :--- |
| `www.creviplay.local` | `A` | `172.20.10.10` | Portal web corporativo y catálogo de juegos |
| `git.creviplay.local` | `A` | `172.20.30.10` | Repositorio interno de código y assets (Gitea) |
| `status.creviplay.local` | `A` | `172.20.30.10` | Panel de monitorización de servicios |
| `sftp.creviplay.local` | `A` | `172.20.30.30` | Servidor SFTP para transferencia de builds |
| `ns1.creviplay.local` | `A` | `172.20.30.20` | Servidor DNS primario (BIND9) |

---

## 3. Catálogo de contenedores y servicios

Para concretar el *stack* definido en el RA1, se han seleccionado imágenes oficiales ligeras y con soporte a largo plazo:

| Contenedor | Imagen Docker | Puertos expuestos (Host → Contenedor) | Política de reinicio | Requisitos que cubre |
| :--- | :--- | :--- | :--- | :--- |
| **`creviplay-proxy`** | `nginx:stable-alpine` | `80:80`, `443:443` | `always` | RNF-001, RNF-003, RNF-005 |
| **`creviplay-web`** | `php:8.2-apache` (web propia HTML5/CSS3/PHP) | *Solo red interna (80)* | `always` | RF-001, RF-002, RNF-002 |
| **`creviplay-db`** | `mariadb:11` | *Ninguno al exterior (3306 interno)* | `always` | RF-001, RF-002, RF-003, RNF-004 |
| **`creviplay-git`** | `gitea/gitea:1.22-rootless` | `2221:2222` (Git SSH) | `always` | RF-003, RN-002 |
| **`creviplay-dns`** | `ubuntu/bind9:latest` | `53:53/udp`, `53:53/tcp` | `always` | RF-004 |
| **`creviplay-sftp`** | `atmoz/sftp:alpine` | `2222:22` | `always` | RF-005, RN-002 |
| **`creviplay-monitor`** | `louislam/uptime-kuma:1` | *Solo vía proxy (3001 interno)* | `always` | RNF-005 |

### Justificación de decisiones clave

* **Web a medida (HTML5 + CSS3 + PHP sobre Apache):** En lugar de un CMS pesado como WordPress, se desarrolla un portal ligero propio. Reduce el consumo de RAM, facilita el diseño *responsive* con CSS3 (Flexbox/Grid), elimina vulnerabilidades asociadas a plugins de terceros y se conecta directamente a MariaDB mediante PHP (`PDO`/`mysqli`) para el catálogo, el devlog y el panel de administración.
* **MariaDB 11:** Motor relacional *open source* de bajo consumo, totalmente compatible con aplicaciones web PHP y Gitea, con soporte nativo para volcados lógicos en caliente (`mariadb-dump`).
* **Gitea (en lugar de GitLab):** GitLab requiere al menos 4–6 GB de RAM solo para arrancar; Gitea consume menos de 200 MB de RAM y cubre sobradamente las necesidades de un estudio de 5–10 personas.
* **Nginx como único punto de entrada:** Centraliza los certificados TLS 1.2/1.3, las cabeceras de seguridad HTTP y el enrutamiento por nombre de dominio (*Virtual Hosts*), evitando exponer directamente el resto de contenedores.

---

## 4. Diseño de la base de datos

El contenedor **`creviplay-db`** alojará **dos bases de datos lógicas independientes** con usuarios distintos y privilegios mínimos (*principio de mínimo privilegio*):

1. **`creviplay_web`** (usuario `web_user`): almacena el catálogo de videojuegos, noticias del devlog, usuarios administradores y mensajes de contacto.
2. **`creviplay_gitea`** (usuario `gitea_user`): almacena los metadatos de repositorios, cuentas del equipo de desarrollo e incidencias internas.

### Modelo lógico principal del portal (`creviplay_web`)

| Tabla | Clave primaria (PK) | Campos principales | Relaciones |
| :--- | :--- | :--- | :--- |
| **`usuarios`** | `id_usuario` | `nombre`, `email` (UNIQUE), `password_hash`, `rol` (`admin`, `editor`), `creado_en` | `1:N` con `devlog_posts` |
| **`videojuegos`** | `id_juego` | `titulo`, `genero`, `plataformas`, `fecha_lanzamiento`, `estado`, `url_steam`, `url_itchio`, `portada_url` | `1:N` con `devlog_posts` |
| **`devlog_posts`** | `id_post` | `titulo`, `contenido`, `fecha_publicacion`, `publicado`, `id_autor` (FK), `id_juego` (FK) | `N:1` con `usuarios` y `videojuegos` |
| **`mensajes_contacto`** | `id_mensaje` | `nombre`, `email`, `asunto`, `mensaje`, `acepta_rgpd`, `recibido_en` | Independiente |

---

## 5. Persistencia de datos y estrategia de copias de seguridad

### 5.1. Volúmenes persistentes

Todos los datos críticos se almacenan fuera de la capa efímera de los contenedores para permitir actualizaciones y redespliegues sin pérdida de información:

| Volumen / Ruta | Contenedor asociado | Contenido persistido |
| :--- | :--- | :--- |
| `vol_db_data` | `creviplay-db` | Archivos de datos de MariaDB (`/var/lib/mysql`) |
| `vol_web_data` (o `./web:/var/www/html`) | `creviplay-web` | Código fuente HTML5, hojas de estilo CSS3, scripts PHP e imágenes del catálogo |
| `vol_gitea_data` | `creviplay-git` | Repositorios Git del estudio y configuración de Gitea |
| `vol_sftp_assets` | `creviplay-sftp` | Directorio enjaulado (*chroot*) con assets 2D/3D y builds |
| `vol_monitor_data` | `creviplay-monitor` | Historial de disponibilidad y configuración de alertas |

### 5.2. Política de backups (RNF-004)

* **Frecuencia:** Diaria a las `03:00` mediante tarea programada en `cron` sobre el host Linux.
* **Contenido:** Volcado lógico comprimido (`mariadb-dump | gzip`) de `creviplay_web` y `creviplay_gitea` + empaquetado incremental (`tar.gz`) de `vol_gitea_data` y configuraciones de `infra/`.
* **Retención:** 7 copias diarias y 4 semanales con rotación automática desde script Bash (`scripts/backup.sh`).

---

## 6. Seguridad desde el diseño y planificación de recursos

### 6.1. Medidas de seguridad planificadas

* **Cortafuegos perimetral (UFW):** Política por defecto `deny incoming`, permitiendo únicamente los puertos `22` (SSH host), `53` (DNS interno), `80/443` (Nginx), `2221` (Git SSH) y `2222` (SFTP).
* **Acceso SSH endurecido:** Autenticación exclusiva por clave pública SSH, deshabilitación de `root` por SSH y protección contra fuerza bruta con **Fail2ban**.
* **Gestión de secretos:** Todas las contraseñas y tokens se inyectan mediante un archivo `.env` local excluido del repositorio en `.gitignore` (subiendo solo una plantilla `.env.example` sin credenciales reales).

### 6.2. Estimación de recursos de hardware

| Servicio | CPU estimada | RAM estimada | Almacenamiento inicial |
| :--- | :---: | :---: | :---: |
| Sistema anfitrión (Ubuntu Server + Docker) | 0,5 vCPU | 1,0 GB | 15 GB |
| `creviplay-proxy` (Nginx) | 0,2 vCPU | 64 MB | 100 MB |
| `creviplay-web` (Web + Devlog) | 0,5 vCPU | 256 MB | 2 GB |
| `creviplay-db` (MariaDB) | 0,5 vCPU | 512 MB | 2 GB |
| `creviplay-git` (Gitea) | 0,5 vCPU | 256 MB | 5 GB |
| `creviplay-dns` (BIND9) | 0,1 vCPU | 64 MB | 100 MB |
| `creviplay-sftp` (OpenSSH SFTP) | 0,2 vCPU | 64 MB | 10 GB |
| `creviplay-monitor` (Uptime Kuma) | 0,2 vCPU | 128 MB | 200 MB |
| **Total estimado** | **~2,7 vCPU** | **~2,35 GB RAM** | **~35 GB** |

El consumo total encaja con amplio margen en un equipo de laboratorio estándar (4 núcleos y 8–16 GB de RAM), garantizando estabilidad durante pruebas y demostraciones.