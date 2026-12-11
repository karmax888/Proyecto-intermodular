# Proyecto Intermodular ASIR — RA1: Caracterización del Reto y Análisis del Contexto

**Propuesta 2:** Infraestructura completa de TI para el estudio de videojuegos CreviPlay  
**Modalidad:** Trabajo individual

---

## 1. Análisis y elección de propuesta

Para el desarrollo del Proyecto Intermodular se han analizado las dos propuestas disponibles basadas en el tejido empresarial de Crevillent: **UNIFAM** (Asociación de Fabricantes de Alfombras) y **CreviPlay** (estudio independiente de desarrollo de videojuegos).

### Comparativa de propuestas

| Criterio | Propuesta 1: Asociación UNIFAM | Propuesta 2: Estudio CreviPlay |
| :--- | :--- | :--- |
| **Sector** | Textil tradicional (alfombras y moquetas). | Tecnológico / Entretenimiento digital (videojuegos indie). |
| **Necesidad principal** | Crear infraestructura desde cero y un catálogo web centralizado para más de 15 empresas. | Infraestructura de TI, servidores de desarrollo/pruebas, control de versiones, web corporativa y soporte a comunidad. |
| **Ventajas** | Estructura clásica muy alineada con despliegue LAMP/WordPress tradicional; problema fácil de acotar. | Entorno moderno y dinámico; permite integrar servicios DevOps (Git, CI/CD, contenedores), monitorización y alta disponibilidad de forma muy natural. |
| **Desventajas** | Menor margen para aplicar arquitecturas modernas de despliegue continuo; enfoque más orientado a gestión de catálogos estáticos. | Mayor exigencia en seguridad, rendimiento y gestión de recursos para entornos de pruebas y descargas. |

### Elección y justificación

Se selecciona la **Propuesta 2: Infraestructura completa de TI para el estudio de videojuegos CreviPlay**.

* **Alineación técnica con ASIR:** Un estudio de videojuegos necesita desde servicios de red básicos (DNS, DHCP, SSH, VPN) hasta servidores web, bases de datos para gestión de usuarios/juegos, repositorios internos de código y copias de seguridad automatizadas.
* **Escalabilidad y modernidad:** Permite justificar de forma realista el uso de contenedores (Docker), automatización de tareas y políticas estrictas de seguridad para proteger la propiedad intelectual (código fuente y assets).
* **Viabilidad en trabajo individual:** Al ser una infraestructura modular, cada servicio puede desplegarse y validarse de forma incremental en un entorno controlado.

---

## 2. RA1.1 — Caracterización del reto

### 2.1. Título del reto

Diseño e implementación de la infraestructura completa de TI, servicios de red y plataforma web para el estudio de videojuegos CreviPlay.

### 2.2. Contexto de la organización

CreviPlay es un pequeño estudio independiente (indie) de desarrollo de videojuegos ubicado en Crevillent (Alicante). El estudio está formado por un equipo multidisciplinar reducido (programadores, artistas 2D/3D y diseñadores) que desarrolla títulos multiplataforma para PC y dispositivos móviles.

Actualmente, el equipo trabaja de forma descentralizada con equipos personales, intercambiando archivos pesados mediante servicios gratuitos en la nube y sin un servidor centralizado que soporte su web corporativa, sus bases de datos ni sus entornos de pruebas.

### 2.3. Problemática identificada

* **Ausencia de infraestructura centralizada:** No existen servidores propios para alojar proyectos, bases de datos o herramientas internas.
* **Riesgo de pérdida de propiedad intelectual:** Sin copias de seguridad automatizadas ni control de versiones interno, un fallo en un equipo local puede destruir semanas de desarrollo.
* **Falta de servicios de red y acceso seguro:** Carecen de DNS interno, gestión centralizada de usuarios y acceso remoto seguro para trabajo híbrido.
* **Presencia web y comunidad limitadas:** No disponen de una plataforma web propia para mostrar sus videojuegos, gestionar noticias, ofrecer soporte técnico o distribuir demos/parches.
* **Falta de entornos de pruebas aislados:** Los desarrolladores prueban servicios y bases de datos en sus propios equipos, provocando inconsistencias.

### 2.4. Objetivos del proyecto

**Objetivo general:**  
Diseñar, desplegar y documentar una infraestructura de TI completa, segura y escalable para CreviPlay que soporte tanto su operativa interna de desarrollo como su presencia web pública.

**Objetivos específicos:**

1. Implementar una arquitectura virtualizada basada en contenedores que aloje todos los servicios del estudio.
2. Desplegar los servicios de red esenciales (DNS, SSH, proxy inverso HTTP/HTTPS y transferencia segura de archivos).
3. Implantar un sistema gestor de bases de datos (SGBD) para la plataforma web y la gestión interna de proyectos/usuarios.
4. Desplegar el portal web corporativo de CreviPlay con escaparate de videojuegos, blog de desarrollo (devlog) y área de gestión.
5. Configurar medidas de seguridad perimetral, cifrado de comunicaciones (TLS/SSL), control de accesos y copias de seguridad automatizadas.
6. Automatizar tareas de administración, monitorización y respaldo mediante scripts en Linux.

### 2.5. Mapa de interesados (Stakeholders)

| Interesado | Clasificación | Nivel de Interés | Nivel de Influencia | Necesidades y expectativas |
| :--- | :--- | :--- | :--- | :--- |
| **Dirección del estudio (CreviPlay)** | Primario | Alto | Alto | Infraestructura fiable, bajo coste, protección de propiedad intelectual y buena imagen corporativa. |
| **Equipo de desarrollo y arte** | Primario | Alto | Medio | Acceso rápido y seguro a repositorios, entornos de pruebas estables y sin pérdidas de datos. |
| **Administrador de sistemas (Alumno)** | Primario | Alto | Alto | Cumplir todos los requisitos técnicos de los módulos de ASIR y entregar documentación clara. |
| **Tutor del Proyecto Intermodular** | Primario | Medio | Alto | Evaluar el cumplimiento de los RA, la viabilidad técnica y la justificación de decisiones. |
| **Jugadores y comunidad** | Secundario | Medio | Bajo | Web rápida, segura (HTTPS), accesible desde móvil y con información actualizada de los juegos. |
| **Publishers e inversores** | Secundario | Bajo | Medio | Percepción de profesionalidad técnica y madurez operativa del estudio. |

---

## 3. RA1.2 — Análisis del contexto

### 3.1. Contexto empresarial

CreviPlay opera como una microempresa tecnológica (entre 5 y 10 personas) con un modelo de negocio basado en el desarrollo y publicación digital de videojuegos propios en plataformas como Steam, itch.io o tiendas móviles, complementado ocasionalmente con servicios de desarrollo para terceros. Su estructura es ágil, pero cuenta con un presupuesto de TI ajustado que exige soluciones *open source* y eficientes.

### 3.2. Contexto tecnológico

El nivel de digitalización del equipo es alto en herramientas de creación (motores como Unity o Godot, diseño gráfico), pero muy bajo en infraestructura de sistemas y redes. No disponen de servidores dedicados, políticas de backup 3-2-1, cortafuegos corporativo ni segmentación de servicios.

### 3.3. Contexto del mercado

El sector del videojuego en España y a nivel global mantiene un crecimiento sostenido, con un ecosistema indie muy competitivo. Las tendencias actuales exigen:

* Comunicación directa con la comunidad (devlogs, soporte y transparencia).
* Despliegue ágil de actualizaciones y entornos reproducibles.
* Alta ciberseguridad para evitar filtraciones de código fuente o ataques DDoS a portales web.

### 3.4. Contexto social y geográfico

Ubicado en Crevillent (Alicante), un municipio históricamente vinculado a la industria textil y de servicios, CreviPlay representa la diversificación hacia la economía digital y el talento tecnológico joven de la comarca del Baix Vinalopó. Su ubicación permite aprovechar costes operativos más reducidos que en grandes capitales, apoyándose en el teletrabajo y la conectividad de fibra óptica para operar en un mercado global.

### 3.5. Análisis DAFO

| **FORTALEZAS (Interno)** | **DEBILIDADES (Interno)** |
| :--- | :--- |
| • Equipo joven con alta capacidad de adaptación tecnológica.<br>• Estructura ágil sin infraestructura heredada (*legacy*) que limite el diseño.<br>• Uso de software libre que reduce costes de licencias. | • Presupuesto limitado para hardware físico o nube comercial.<br>• Ausencia previa de administración de sistemas dedicada.<br>• Dependencia actual de equipos personales sin copias de seguridad. |

| **OPORTUNIDADES (Externo)** | **AMENAZAS (Externo)** |
| :--- | :--- |
| • Crecimiento del mercado global de videojuegos indie.<br>• Madurez de tecnologías de contenedores (Docker) para desplegar servicios profesionales a bajo coste.<br>• Posibilidad de captar talento local de ciclos formativos como ASIR. | • Alta competencia internacional en el sector.<br>• Incremento de ciberataques (ransomware, robo de código) dirigidos a pymes tecnológicas.<br>• Caídas de servicio durante lanzamientos que dañen la reputación del estudio. |

---

## 4. RA1.3 — Definición del alcance

### 4.1. Alcance funcional

**Incluido en el proyecto:**

* Infraestructura virtualizada completa con segmentación de redes internas.
* Portal web corporativo de CreviPlay (catálogo de juegos, noticias/devlog, formulario de contacto y panel de administración).
* Base de datos relacional para el portal web y la gestión interna.
* Servicios de red corporativos: DNS interno, acceso remoto seguro (SSH con claves), transferencia segura de archivos (SFTP) y proxy inverso con HTTPS.
* Servicio de control de versiones interno (Gitea o GitLab ligero) para el equipo de desarrollo.
* Sistema de copias de seguridad automatizadas y monitorización básica del estado de los servicios.

**Excluido del proyecto:**

* Desarrollo del código fuente de los videojuegos del estudio.
* Implementación de servidores dedicados de juego multijugador en tiempo real (*matchmaking* de baja latencia).
* Pasarela de pagos o tienda e-commerce propia (las ventas se realizan mediante enlaces externos a Steam/itch.io).
* Adquisición de hardware físico empresarial de alto coste.

### 4.2. Alcance técnico

* **Plataforma de despliegue:** Docker y Docker Compose sobre sistema anfitrión GNU/Linux (Ubuntu Server).
* **Sistemas Operativos:** Ubuntu Server / Debian (contenedores y host).
* **Servicios Web y Proxy:** Nginx (proxy inverso y terminación SSL/TLS) y Apache/PHP o WordPress/aplicación web a medida.
* **Base de Datos:** MariaDB o PostgreSQL.
* **Servicios de Red:** BIND9 / Dnsmasq (DNS), OpenSSH (administración remota y SFTP).
* **Seguridad y Alta Disponibilidad:** Cortafuegos UFW/iptables, certificados SSL/TLS, Fail2ban, réplica/volúmenes persistentes y políticas de reinicio automático (`restart: always`) + backups programados con `cron` y scripts en Bash.

### 4.3. Alcance temporal

| Fase | Hitos y entregables principales | Temporalización estimada |
| :--- | :--- | :--- |
| **Fase 1: Análisis (RA1)** | Elección de propuesta, caracterización del reto, DAFO, alcance y matriz de requisitos. | Mes 1 |
| **Fase 2: Diseño (RA2)** | Arquitectura de red, esquema de contenedores, modelo de BD y planificación de recursos. | Mes 2 |
| **Fase 3: Implementación (RA3)** | Despliegue de contenedores, configuración de servicios de red, BD, web y scripts de automatización. | Meses 3-4 |
| **Fase 4: Seguridad y pruebas (RA4)** | Endurecimiento (*hardening*), pruebas de carga, simulación de fallos, backups y monitorización. | Mes 5 |
| **Fase 5: Documentación y defensa** | Memoria técnica final en GitHub/MkDocs y defensa individual del proyecto. | Mes 6 |

### 4.4. Alcance de recursos

* **Recursos humanos:** Desarrollo 100 % individual por el alumno, con seguimiento periódico del tutor del módulo.
* **Recursos materiales:** Ordenador personal/equipo del aula con soporte de virtualización (mínimo 8-16 GB de RAM y 4 núcleos) y conexión a Internet.
* **Presupuesto:** 0 € en licencias de software (*stack* 100 % *open source* y gratuito en entorno de laboratorio).

### 4.5. Elección y justificación de la plataforma de virtualización

| Plataforma | Ventajas | Inconvenientes para este proyecto |
| :--- | :--- | :--- |
| **GNS3** | Excelente para simular routers Cisco y topologías de red complejas. | Alto consumo de RAM/CPU al levantar múltiples servidores completos; menos ágil para desplegar servicios web y DevOps modernos. |
| **AWS** | Escalabilidad real en la nube y servicios gestionados profesionales. | Riesgo de costes inesperados fuera de la capa gratuita; dependencia de conexión constante y límites de cuentas educativas. |
| **Docker** | Consumo mínimo de recursos, despliegue reproducible mediante código (`docker-compose.yml`), aislamiento por servicio y estándar actual en estudios de software. | No simula hardware de red de capa 2/3 complejo (aunque sí redes virtuales aisladas). |

**Decisión:** Se elige **Docker (con Docker Compose sobre Linux)**. Permite levantar toda la infraestructura de CreviPlay (web, base de datos, DNS, proxy inverso, repositorio Git y monitorización) en un único equipo local con total reproducibilidad, facilidad para versionar la infraestructura en GitHub y un rendimiento óptimo para trabajo individual.

---

## 5. RA1.4 — Establecimiento de requisitos

### 5.1. Requisitos Funcionales (RF)

* **RF-001:** El portal web debe mostrar el catálogo de videojuegos de CreviPlay con ficha técnica, capturas y enlaces de descarga.
* **RF-002:** La plataforma debe incluir un blog de desarrollo (devlog) y un panel de administración con autenticación para publicar noticias.
* **RF-003:** El sistema debe proporcionar un servidor de control de versiones interno para alojar los proyectos del estudio.
* **RF-004:** La infraestructura debe resolver nombres de dominio internos mediante un servicio DNS propio.
* **RF-005:** El sistema debe permitir la transferencia segura de archivos (assets y compilaciones) mediante SFTP.
* **RF-006:** El administrador debe poder gestionar usuarios, permisos y servicios de forma remota y segura mediante SSH.

### 5.2. Requisitos No Funcionales (RNF)

* **RNF-001:** El tiempo de carga del portal web corporativo debe ser inferior a 2 segundos en condiciones normales.
* **RNF-002:** El diseño del portal web debe ser *responsive*, adaptándose a ordenadores, tabletas y móviles.
* **RNF-003:** Todas las comunicaciones web deben estar cifradas mediante HTTPS (TLS 1.2 o superior).
* **RNF-004:** El sistema debe realizar copias de seguridad automáticas diarias de las bases de datos y archivos críticos.
* **RNF-005:** Los servicios críticos deben disponer de recuperación automática ante fallos y políticas de reinicio para garantizar alta disponibilidad.
* **RNF-006:** La infraestructura debe estar completamente definida como código (Docker Compose) para permitir su redespliegue en menos de 10 minutos.

### 5.3. Requisitos del Negocio (RN)

* **RN-001:** Profesionalizar la imagen digital de CreviPlay para atraer jugadores, *publishers* e inversores.
* **RN-002:** Proteger la propiedad intelectual del estudio evitando pérdidas de código o accesos no autorizados.
* **RN-003:** Garantizar el cumplimiento de la normativa vigente de protección de datos (RGPD/LOPDGDD) en formularios y cuentas de usuario.
* **RN-004:** Mantener un coste de licencias de software de 0 € mediante el uso de tecnologías *open source*.

### 5.4. Cobertura por módulos de ASIR

* **ASGBD:** Instalación, configuración, optimización, gestión de usuarios/permisos y copias de seguridad de la base de datos (MariaDB/PostgreSQL).
* **ASO:** Administración del host Linux, gestión de usuarios/grupos, automatización con scripts Bash, programación de tareas (`cron`) y monitorización de recursos.
* **IAW:** Despliegue y configuración de la aplicación web corporativa, integración con la base de datos y entorno de contenedores.
* **Servicios de Red e Internet (SRI):** Configuración de DNS interno, proxy inverso Nginx, HTTP/HTTPS, SSH y SFTP.
* **Seguridad y Alta Disponibilidad (SAD):** Cifrado SSL/TLS, cortafuegos, protección contra fuerza bruta (Fail2ban), control de accesos, backups automatizados y recuperación ante fallos.

### 5.5. Matriz de requisitos

| ID | Tipo | Descripción resumida | Módulos ASIR | Estado |
| :--- | :--- | :--- | :--- | :--- |
| **RF-001** | Funcional | Catálogo web de videojuegos con ficha técnica y enlaces | IAW, ASGBD | Planificado |
| **RF-002** | Funcional | Blog devlog y panel de administración autenticado | IAW, ASGBD, SAD | Planificado |
| **RF-003** | Funcional | Servidor de control de versiones interno (Gitea/GitLab) | ASO, IAW, SRI | Planificado |
| **RF-004** | Funcional | Resolución de nombres internos con DNS propio | SRI | Planificado |
| **RF-005** | Funcional | Transferencia segura de assets y builds por SFTP | SRI, SAD | Planificado |
| **RF-006** | Funcional | Administración remota segura por SSH con claves | ASO, SRI, SAD | Planificado |
| **RNF-001** | No funcional | Tiempo de carga del portal web < 2 segundos | IAW, SRI | Planificado |
| **RNF-002** | No funcional | Diseño web *responsive* (PC, tablet y móvil) | IAW | Planificado |
| **RNF-003** | No funcional | Comunicaciones web cifradas mediante HTTPS (TLS 1.2+) | SRI, SAD | Planificado |
| **RNF-004** | No funcional | Backups automáticos diarios de BD y archivos críticos | ASGBD, ASO, SAD | Planificado |
| **RNF-005** | No funcional | Recuperación automática y políticas de reinicio en servicios | ASO, SAD | Planificado |
| **RNF-006** | No funcional | Infraestructura como código (Docker Compose) desplegable < 10 min | ASO, IAW, SAD | Planificado |
| **RN-001** | Negocio | Profesionalizar imagen digital de CreviPlay | IAW | Planificado |
| **RN-002** | Negocio | Proteger la propiedad intelectual (código y assets) | SAD, ASO | Planificado |
| **RN-003** | Negocio | Cumplimiento de normativa RGPD/LOPDGDD | SAD, ASGBD | Planificado |
| **RN-004** | Negocio | Coste de licencias de software de 0 € (*open source*) | Todos | Planificado |