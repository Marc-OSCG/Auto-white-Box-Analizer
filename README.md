# 🔐 Security Code Analyzer — Análisis de seguridad automático con IA local

Herramienta de análisis de seguridad de caja blanca para proyectos web. Analiza automáticamente todo el código del repositorio en busca de vulnerabilidades cada vez que se hace `git pull`, usando modelos de IA que corren **100% en local**, sin coste y sin enviar código a ningún servidor externo.

---

## ¿Qué hace?

```
gpull
   └─► git pull --all
          └─► Detecta todos los ficheros relevantes del proyecto
                 └─► Envía cada fichero a Ollama (IA local)
                        └─► Muestra hallazgos en terminal
                               └─► Guarda reporte completo en ~/security-reports/
```

**Vulnerabilidades que detecta:**
- 🔴 Inyecciones SQL y comandos OS
- 🔴 XSS reflejado y almacenado
- 🟠 IDOR y problemas de autorización
- 🟠 Credenciales hardcodeadas
- 🟡 Path Traversal y SSRF
- 🟡 Configuraciones inseguras

---

## Requisitos

- Ubuntu / Debian (o cualquier distro Linux)
- [Ollama](https://ollama.com) instalado
- Modelo de IA descargado (ver sección de modelos recomendados)
- Proyecto con repositorio Git inicializado

---

## Instalación

### 1. Instalar Ollama

```bash
curl -fsSL https://ollama.com/install.sh | sh
```

Verifica la instalación:

```bash
ollama --version
```

### 2. Descargar un modelo de IA

Elige según tu hardware:

| Hardware | Modelo recomendado | Tamaño |
|---|---|---|
| 4GB VRAM / 8GB RAM | `qwen2.5-coder:7b` | ~4GB |
| 8GB VRAM / 16GB RAM | `llama3.1:8b` | ~5GB |
| 16GB VRAM / 32GB RAM | `qwen2.5-coder:32b` | ~20GB |
| 16GB VRAM+ / 32GB RAM | `deepseek-r1:32b` | ~20GB |

```bash
# Ejemplo con el modelo recomendado para análisis de seguridad
ollama pull qwen2.5-coder:32b
```

### 3. Instalar el script

```bash
# Copiar el script a tu home
cp git-pull-secure.sh ~/git-pull-secure.sh
chmod +x ~/git-pull-secure.sh
```

Edita la primera línea del script para ajustar el modelo que has descargado:

```bash
MODEL="qwen2.5-coder:32b"   # cambia esto por tu modelo
```

### 4. Crear el alias gpull

```bash
echo "alias gpull='~/git-pull-secure.sh'" >> ~/.bashrc
source ~/.bashrc
```

### 5. Activar el hook en tu repositorio (opcional)

Si quieres que se dispare automáticamente al hacer `git pull`:

```bash
cd /ruta/a/tu/proyecto
nano .git/hooks/post-merge
```

```bash
#!/bin/bash
~/git-pull-secure.sh
```

```bash
chmod +x .git/hooks/post-merge
```

---

## Uso

Desde cualquier directorio con un repositorio Git:

```bash
gpull
```

### Ejemplo de salida

```
🔄 Actualizando repositorio...
🔍 Analizando TODO el código del proyecto...

  [1/5] Revisando: ./login/login.php
  [2/5] Revisando: ./db/queries.php

  ⚠️  HALLAZGOS en ./db/queries.php:
  🔴 CRÍTICO
  Vulnerabilidad: SQL Injection
  Línea: 47
  Descripción: La query concatena input del usuario sin sanitizar
  Remediación: Usar prepared statements

  [3/5] Revisando: ./includes/header.php
  [4/5] Revisando: ./js/main.js
  [5/5] Revisando: ./config/database.php

  ⚠️  HALLAZGOS en ./config/database.php:
  🔴 CRÍTICO
  Vulnerabilidad: Credenciales hardcodeadas
  Línea: 5
  Descripción: Usuario y contraseña de BD visibles en el código fuente
  Remediación: Usar variables de entorno (.env)

========================================
  ANÁLISIS COMPLETADO
  Ficheros analizados: 5
  Ficheros con hallazgos: 2
  Reporte: ~/security-reports/report_completo_20260513_120000.txt
========================================
```

Los reportes completos se guardan en `~/security-reports/` con timestamp.

---

## Extensiones analizadas

```
.py .js .ts .php .java .go .rb .html .sql .sh .config .conf .yml .yaml
```

El script excluye automáticamente `.git/`, `node_modules/`, `vendor/` y `.env`.

---

## Modelos recomendados por caso de uso

| Modelo | Mejor para | Velocidad |
|---|---|---|
| `qwen2.5-coder:7b` | Análisis rápido, hardware limitado | ⚡⚡⚡ |
| `llama3.1:8b` | Equilibrio calidad/velocidad | ⚡⚡ |
| `qwen2.5-coder:32b` | Análisis preciso de código | ⚡ |
| `deepseek-r1:32b` | Mejor razonamiento, lógica compleja | ⚡ |

---

## Gestión de modelos Ollama

```bash
# Ver modelos instalados
ollama list

# Eliminar un modelo
ollama rm nombre-del-modelo

# Cambiar de modelo
# Edita MODEL en ~/git-pull-secure.sh
```

---

## Ventajas frente a herramientas cloud

- ✅ **Gratuito** — sin coste de API ni suscripciones
- ✅ **Privado** — el código nunca sale de tu máquina
- ✅ **Sin límites** — analiza proyectos enteros sin restricciones
- ✅ **Automatizado** — se integra en tu flujo de trabajo con Git
- ✅ **Offline** — funciona sin conexión a internet

---

## Licencia

MIT
