#!/bin/bash
# ============================================================
#  Installation du cron job de veille IA quotidienne à 8h00
#  Usage : bash setup_cron.sh [--remove]
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CRON_CMD="0 8 * * * $SCRIPT_DIR/run_daily_news.sh"
MARKER="# veille-ia-quotidienne"

remove_cron() {
    crontab -l 2>/dev/null | grep -v "$MARKER" | crontab -
    echo "✓ Cron job supprimé."
}

install_cron() {
    # Vérifie si déjà installé
    if crontab -l 2>/dev/null | grep -q "$MARKER"; then
        echo "⚠  Le cron job est déjà installé. Supprimez-le d'abord avec : bash setup_cron.sh --remove"
        exit 1
    fi

    # Ajoute le cron job
    (crontab -l 2>/dev/null; echo "$CRON_CMD $MARKER") | crontab -

    echo ""
    echo "✓ Cron job installé avec succès !"
    echo ""
    echo "  Planification : tous les jours à 08h00"
    echo "  Script        : $SCRIPT_DIR/run_daily_news.sh"
    echo "  Logs          : $SCRIPT_DIR/rapports/cron_YYYY-MM-DD.log"
    echo ""
    echo "Crontab actuel :"
    crontab -l
}

if [ "${1:-}" = "--remove" ]; then
    remove_cron
else
    install_cron
fi
