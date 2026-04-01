#!/bin/bash
# ============================================================
#  Veille IA quotidienne — lanceur avec musique de fin
#  Exécuté par la tâche planifiée Claude Code Desktop
#  Usage : bash run_daily_news.sh [--music-only]
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/rapports/cron_$(date +%Y-%m-%d).log"
MUSIC_FILE="$HOME/Desktop/tâches planifiées/scooby.waw"
CLAUDE_BIN="/opt/node22/bin/claude"
REPORT_FILE="$SCRIPT_DIR/rapports/veille_ia_$(date +%Y-%m-%d).txt"

# --- Fonction lecture audio ---
play_music() {
    local file="$1"
    if [ ! -f "$file" ]; then
        echo "⚠  Fichier audio introuvable : $file" | tee -a "$LOG_FILE"
        return 1
    fi

    if command -v aplay &>/dev/null; then
        aplay "$file" 2>/dev/null &
    elif command -v paplay &>/dev/null; then
        paplay "$file" 2>/dev/null &
    elif command -v ffplay &>/dev/null; then
        ffplay -nodisp -autoexit "$file" 2>/dev/null &
    elif command -v mpg123 &>/dev/null; then
        mpg123 -q "$file" 2>/dev/null &
    elif command -v cvlc &>/dev/null; then
        cvlc --play-and-exit "$file" 2>/dev/null &
    elif command -v mplayer &>/dev/null; then
        mplayer -really-quiet "$file" 2>/dev/null &
    else
        echo "⚠  Aucun lecteur audio trouvé (aplay, paplay, ffplay, mpg123, vlc, mplayer)." | tee -a "$LOG_FILE"
        return 1
    fi

    echo "♪  Lecture de la musique de fin : $(basename "$file")" | tee -a "$LOG_FILE"
    return 0
}

# --- Mode --music-only : appelé en fin de tâche planifiée Claude Code ---
if [ "${1:-}" = "--music-only" ]; then
    play_music "$MUSIC_FILE"
    exit 0
fi

# --- Exécution complète (mode manuel) ---

# Chargement de l'environnement utilisateur (clé API, PATH, etc.)
if [ -f "$HOME/.profile" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.profile" 2>/dev/null || true
fi
if [ -f "$HOME/.bashrc" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.bashrc" 2>/dev/null || true
fi

mkdir -p "$SCRIPT_DIR/rapports"

PROMPT="Tu es un assistant de veille technologique IA.
Aujourd'hui c'est le $(date '+%d/%m/%Y').

Effectue une veille complète avec recherche web sur :
1. **Claude Code** : nouvelles fonctionnalités, mises à jour, annonces récentes.
2. **Claude & Anthropic** : nouveaux modèles, annonces produits, recherches publiées.
3. **Grosses actualités IA du moment** : OpenAI, Google DeepMind, Meta AI, Mistral, régulation, etc.

Pour chaque catégorie, donne les 3-5 actualités les plus importantes avec source et date.
Formate avec des sections claires. Sois précis et factuel.

Sauvegarde le rapport final dans le fichier : $REPORT_FILE"

{
    echo "========================================"
    echo " Démarrage veille IA (Claude Code) — $(date '+%d/%m/%Y %H:%M:%S')"
    echo "========================================"

    "$CLAUDE_BIN" \
        --dangerously-skip-permissions \
        --output-format text \
        -p "$PROMPT" \
        --cwd "$SCRIPT_DIR"
    EXIT_CODE=$?

    if [ $EXIT_CODE -eq 0 ]; then
        echo ""
        echo "✓ Veille terminée avec succès."
        echo "  Rapport : $REPORT_FILE"
    else
        echo ""
        echo "✗ Erreur lors de la veille (code: $EXIT_CODE)."
        echo "  Fallback vers le script Python..."
        /usr/local/bin/python3 "$SCRIPT_DIR/daily_ai_news.py"
    fi

    echo "========================================"
    echo " Fin — $(date '+%d/%m/%Y %H:%M:%S')"
    echo "========================================"

} 2>&1 | tee "$LOG_FILE"

play_music "$MUSIC_FILE"

exit 0
