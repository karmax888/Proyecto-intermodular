# Proyecto Intermodular ASIR — RA4: Seguridad, Backups, Monitorización y Pruebas

**Proyecto:** Infraestructura completa de TI para el estudio de videojuegos **CreviPlay**  
**Fase:** Fase 4 — Bastionado (*hardening*), automatización de copias de seguridad, monitorización y validación de red

---

## 1. Bastionado (*Hardening*) del servidor anfitrión (Ubuntu Server)

Para el despliegue en producción sobre **Ubuntu Server**, se define una política de seguridad perimetral y de acceso basada en el principio de mínimo privilegio:

### 1.1. Cortafuegos perimetral (`UFW`)
Se aplica denegación por defecto a todo el tráfico entrante, abriendo exclusivamente los puertos estrictamente necesarios:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp     # Administración SSH (restringible a IP de oficina/VPN)
sudo ufw allow 80/tcp     # HTTP (Nginx -> redirección a HTTPS)
sudo ufw allow 443/tcp    # HTTPS (Nginx)
sudo ufw allow 2221/tcp   # Git sobre SSH (Gitea)
sudo ufw allow 2222/tcp   # Transferencia segura de assets (SFTP)
sudo ufw enable
```

### 1.2. Endurecimiento de SSH y protección frente a fuerza bruta (`Fail2ban`)
* **SSH (`/etc/ssh/sshd_config`):** deshabilitación del acceso directo como `root` (`PermitRootLogin no`) y uso exclusivo de autenticación por clave pública (`PasswordAuthentication no`).
* **Fail2ban:** monitorización de intentos fallidos en SSH y Nginx con bloqueo temporal de IPs atacantes (`maxretry = 5`, `bantime = 1h`).
* **Gestión de secretos:** exclusión estricta de `infra/.env` y `backups/` en `.gitignore`, dejando únicamente `infra/.env.example` como plantilla pública.

---

## 2. Aislamiento de redes y verificación de seguridad

En `infra/docker-compose.yml` la red `net_backend` (`172.20.20.0/24`) está configurada con el parámetro `internal: true`. Esto garantiza que el contenedor `creviplay-db` (MariaDB):
* **No expone el puerto `3306`** al host ni a Internet.
* **Carece de enrutamiento exterior**, evitando la exfiltración directa de datos.
* Solo acepta conexiones internas desde `creviplay-web` y `creviplay-git`.

Comandos de verificación ejecutados:
```bash
# Confirmar flag internal=true en la red de base de datos
docker network inspect infra_net_backend --format "Internal: {{.Internal}}"

# Verificar ausencia de conectividad saliente desde MariaDB
docker exec creviplay-db bash -c "timeout 3 bash -c '</dev/tcp/1.1.1.1/53' 2>/dev/null && echo 'CON_INTERNET' || echo 'AISLADO_OK'"
```

---

## 3. Automatización de copias de seguridad (`scripts/backup.sh`)

Para dar cumplimiento al requisito **`RNF-004`**, se ha desarrollado el script `scripts/backup.sh`, que realiza tres respaldos empaquetados y fechados en `backups/YYYYMMDD_HHMMSS/`:

1. **Base de datos MariaDB:** volcado lógico en caliente con `mariadb-dump --single-transaction` de `creviplay_web` y `creviplay_gitea`, comprimido en formato `.sql.gz`.
2. **Repositorios Git (Gitea):** copia comprimida (`.tar.gz`) del volumen persistente `/var/lib/gitea` mediante un contenedor temporal `alpine:3.20`.
3. **Configuración de infraestructura:** archivo `.tar.gz` con `docker-compose.yml`, Nginx, BIND9 y `init.sql` (excluyendo `.env`).
4. **Rotación automática:** eliminación de copias con una antigüedad superior a **7 días** (`find ... -mtime +7`).

### Programación diaria en `cron` (Ubuntu Server)
```cron
# Copia diaria a las 03:00 AM con registro de actividad
0 3 * * * /opt/creviplay/scripts/backup.sh >> /var/log/creviplay-backup.log 2>&1
```

---

## 4. Monitorización y acceso por dominios internos

### 4.1. Validación de Virtual Hosts en Nginx
Tras mapear los dominios internos (`www.creviplay.local`, `git.creviplay.local` y `status.creviplay.local`) hacia el proxy inverso, se verificó el enrutamiento HTTP completo hacia los tres servicios web:

| Dominio interno | Servicio destino | Puerto interno | Estado |
| :--- | :--- | :---: | :---: |
| `http://www.creviplay.local` | Portal web CreviPlay (`creviplay-web`) | `80` | Operativo |
| `http://git.creviplay.local` | Gitea (`creviplay-git`) | `3000` | Operativo |
| `http://status.creviplay.local` | Uptime Kuma (`creviplay-monitor`) | `3001` | Operativo |

### 4.2. Monitores configurados en Uptime Kuma
Desde `creviplay-monitor` (conectado a `net_interna`) se vigila la disponibilidad continua de los servicios críticos:
* **CreviPlay Web:** sonda `HTTP(s)` contra `http://creviplay-proxy:80`.
* **CreviPlay Gitea:** sonda `HTTP(s)` contra `http://creviplay-git:3000`.
* **CreviPlay SFTP:** sonda `TCP Port` contra `creviplay-sftp:22`.

---

## 5. Incidencias detectadas y resueltas en Fase 4

* **Respuesta vacía (`ERR_EMPTY_RESPONSE`) al acceder a `www.creviplay.local`:** al inspeccionar el contenedor `creviplay-proxy` con `wget http://127.0.0.1` (`Connection refused`) se detectó que el archivo `infra/nginx/default.conf` no había quedado guardado con las directivas `server`, por lo que Nginx arrancaba sus *workers* sin abrir el puerto `80`. Tras guardar la configuración, validar con `nginx -t` y reiniciar el contenedor, los tres *Virtual Hosts* respondieron correctamente.