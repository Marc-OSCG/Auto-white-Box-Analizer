#!/bin/bash

MODEL="qwen2.5-coder:32b"
REPORT_DIR="$HOME/security-reports"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="$REPORT_DIR/report_completo_$TIMESTAMP.txt"
EXTENSIONS="py|js|ts|php|java|go|rb|html|sql|sh|config|conf|yml|yaml"
PROMPT_TMP="/tmp/ollama_prompt_$$.txt"

mkdir -p "$REPORT_DIR"

echo "🔄 Actualizando repositorio..."
git pull --all 2>/dev/null

echo ""
echo "🔍 Analizando TODO el código del proyecto..."
echo ""

{
    echo "========================================"
    echo "  REPORTE DE SEGURIDAD COMPLETO"
    echo "  Fecha: $TIMESTAMP"
    echo "  Proyecto: $(basename $(pwd))"
    echo "========================================"
    echo ""
} > "$REPORT_FILE"

# Guardar ficheros en array respetando espacios en nombres
mapfile -d '' FICHEROS < <(find . \
    -not -path './.git/*' \
    -not -path './node_modules/*' \
    -not -path './vendor/*' \
    -not -path './.env*' \
    -type f \
    -print0 | grep -z -E "\.($EXTENSIONS)$")

TOTAL=${#FICHEROS[@]}

if [ "$TOTAL" -eq 0 ]; then
    echo "ℹ️  No hay ficheros relevantes para analizar."
    exit 0
fi

ACTUAL=0
HALLAZGOS=0

for FICHERO in "${FICHEROS[@]}"; do
    ACTUAL=$((ACTUAL + 1))
    echo "  [$ACTUAL/$TOTAL] Revisando: $FICHERO"

    CONTENIDO=$(cat "$FICHERO" 2>/dev/null)

    if [ -z "$CONTENIDO" ]; then
        continue
    fi

    printf '%s\n' "Eres un experto en seguridad web y pentester. Analiza este fichero buscando vulnerabilidades de seguridad.

Fichero: $FICHERO

CÓDIGO A ANALIZAR:
$CONTENIDO

Busca ÚNICAMENTE:
- Inyecciones SQL, comandos OS
- XSS reflejado, almacenado
- IDOR
- Credenciales hardcodeadas
- Path Traversal
- Configuraciones inseguras

Responde con los hallazgos encontrados usando 🔴 CRÍTICO / 🟠 ALTO / 🟡 MEDIO / 🔵 BAJO
Si no hay vulnerabilidades responde ÚNICAMENTE: ✅ Sin hallazgos" > "$PROMPT_TMP"

    RESULT=$(ollama run "$MODEL" < "$PROMPT_TMP" 2>/dev/null)

    {
        echo "----------------------------------------"
        echo "Fichero: $FICHERO"
        echo "----------------------------------------"
        echo "$RESULT"
        echo ""
    } >> "$REPORT_FILE"

    if echo "$RESULT" | grep -qE "🔴|🟠|🟡|🔵|CRÍTICO|ALTO|MEDIO|BAJO"; then
        HALLAZGOS=$((HALLAZGOS + 1))
        echo ""
        echo "  ⚠️  HALLAZGOS en $FICHERO:"
        echo "$RESULT"
        echo ""
    fi
done

rm -f "$PROMPT_TMP"

echo ""
echo "========================================"
echo "  ANÁLISIS COMPLETADO"
echo "  Ficheros analizados: $TOTAL"
echo "  Ficheros con hallazgos: $HALLAZGOS"
echo "  Reporte: $REPORT_FILE"
echo "========================================"
