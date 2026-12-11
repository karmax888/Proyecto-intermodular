# Proyecto Intermodular 2.º ASIR — Infraestructura TI para Estudio CreviPlay

Repositorio oficial de documentación e infraestructura como código del **Proyecto Intermodular** del Ciclo Formativo de Grado Superior en **Administración de Sistemas Informáticos en Red (ASIR)**.

* **Modalidad:** Trabajo individual
* **Propuesta seleccionada:** Propuesta 2 — Estudio independiente de videojuegos **CreviPlay** (Crevillent, Alicante)

---

## Objetivo del proyecto

Diseñar, desplegar y documentar una infraestructura de TI completa, segura y escalable basada en contenedores **Docker** sobre **Linux**, que soporte tanto la operativa interna de desarrollo del estudio como su presencia web pública.

## Stack tecnológico previsto

* **Virtualización y contenedores:** Docker y Docker Compose sobre Ubuntu Server / Debian
* **Web y proxy inverso:** Nginx (SSL/TLS) + aplicación web corporativa / devlog
* **Bases de datos:** MariaDB / PostgreSQL
* **Servicios de red:** DNS interno (BIND9 / Dnsmasq), OpenSSH y SFTP
* **Control de versiones interno:** Gitea / GitLab ligero
* **Seguridad y automatización:** UFW/iptables, Fail2ban, TLS 1.2+, backups con `cron` y scripts en Bash

---

## Documentación por fases

| Fase | Contenido | Documento | Estado |
| :--- | :--- | :--- | :--- |
| **Fase 1 (RA1)** | Caracterización del reto, análisis del contexto, DAFO, alcance y requisitos | [RA1 — Análisis](docs/ra1-analisis.md) | Completado |
| **Fase 2 (RA2)** | Diseño de arquitectura de red, contenedores y modelo de BD | [RA2 — Diseño](docs/ra2-diseno.md) | Completado |
| **Fase 3 (RA3)** | Implementación del portal web, Docker Compose, DNS y BD | [RA3 — Implementación](docs/ra3-implementacion.md) | Completado |
| **Fase 4 (RA4)** | Seguridad (*hardening*), pruebas, backups y monitorización | [RA4 — Seguridad y Pruebas](docs/ra4-seguridad-pruebas.md) | Completado |
| **Fase 5** | Conclusiones, mejoras futuras y guion de defensa | [Fase 5 — Conclusiones y Defensa](docs/ra5-conclusiones-defensa.md) | Completado |