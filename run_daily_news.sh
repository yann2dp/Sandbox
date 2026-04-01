#!/bin/bash
# ============================================================
#  Veille IA quotidienne — lanceur avec musique de fin
#  Cron : 0 8 * * * /home/user/Sandbox/run_daily_news.sh
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/rapports/cron_$(date +%Y-%m-%d).log"
MUSIC_FILE="$HOME/Desktop/tâches planifiées/scooby.waw"

# Chargement de l'environnement utilisateur (clé API, PATH, etc.)
# On essaie d'abord .profile puis .bashrc
if [ -f "$HOME/.profile" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.profile" 2>/dev/null || true
fi
if [ -f "$HOME/.bashrc" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.bashrc" 2>/dev/null || true
fi

mkdir -p "$SCRIPT_DIR/rapports"

{
    echo "========================================"
    echo " Démarrage veille IA — $(date '+%d/%m/%Y %H:%M:%S')"
    echo "========================================"

    # Lancement du script Python
    /usr/local/bin/python3 "$SCRIPT_DIR/daily_ai_news.py"
    EXIT_CODE=$?

    if [ $EXIT_CODE -eq 0 ]; then
        echo ""
        echo "✓ Veille terminée avec succès."
    else
        echo ""
        echo "✗ Erreur lors de la veille (code: $EXIT_CODE)."
    fi

    echo "========================================"
    echo " Fin — $(date '+%d/%m/%Y %H:%M:%S')"
    echo "========================================"

} 2>&1 | tee "$LOG_FILE"

# --- Lecture de la musique de fin ---
play_music() {
    local file="$1"
    if [ ! -f "$file" ]; then
        echo "⚠  Fichier audio introuvable : $file" | tee -a "$LOG_FILE"
        return 1
    fi

    # Essai des lecteurs audio disponibles (du plus courant au moins courant)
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

play_music "$MUSIC_FILE"

exit 0
