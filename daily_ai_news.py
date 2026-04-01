#!/usr/bin/env python3
"""
Veille quotidienne IA — Claude Code, Anthropic & actualités IA du jour.
Utilise le modèle Claude Opus 4.6 avec web_search pour récupérer les dernières infos.
"""

import anthropic
import datetime
import os
import sys

OUTPUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "rapports")


def run_daily_watch() -> str:
    today = datetime.date.today().strftime("%d/%m/%Y")

    client = anthropic.Anthropic()

    print(f"\n{'='*60}")
    print(f"  VEILLE IA QUOTIDIENNE — {today}")
    print(f"{'='*60}\n")
    print("Recherche en cours, merci de patienter...\n")

    prompt = f"""Tu es un assistant spécialisé en veille technologique sur l'intelligence artificielle.

Aujourd'hui, {today}, effectue une veille complète et recherche les actualités du jour sur :

1. **Claude Code** : nouvelles fonctionnalités, mises à jour, annonces d'Anthropic concernant Claude Code (l'outil CLI/IDE).
2. **Claude & Anthropic** : nouvelles versions de modèles, annonces produits, recherches publiées, partenariats, actualités de l'entreprise.
3. **Grosses actualités IA du moment** : les événements majeurs dans le domaine de l'IA (OpenAI, Google DeepMind, Meta AI, Mistral, startups importantes, régulation, etc.).

Pour chaque catégorie :
- Donne les 3 à 5 actualités les plus importantes du jour ou de la semaine
- Indique la source et la date si disponible
- Ajoute un bref résumé en 2-3 phrases pour chaque actualité

Formate la réponse de manière claire avec des sections bien délimitées. Sois précis et factuel."""

    full_report = []
    tools = [
        {"type": "web_search_20260209", "name": "web_search"}
    ]

    with client.messages.stream(
        model="claude-opus-4-6",
        max_tokens=8192,
        thinking={"type": "adaptive"},
        tools=tools,
        messages=[{"role": "user", "content": prompt}],
    ) as stream:
        for event in stream:
            if event.type == "content_block_start":
                if event.content_block.type == "text":
                    pass  # will be printed via delta
            elif event.type == "content_block_delta":
                if event.delta.type == "text_delta":
                    print(event.delta.text, end="", flush=True)
                    full_report.append(event.delta.text)

        final_message = stream.get_final_message()

    report_text = "".join(full_report)

    # Sauvegarde du rapport
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    filename = f"veille_ia_{datetime.date.today().strftime('%Y-%m-%d')}.txt"
    report_path = os.path.join(OUTPUT_DIR, filename)

    with open(report_path, "w", encoding="utf-8") as f:
        f.write(f"VEILLE IA — {today}\n")
        f.write("=" * 60 + "\n\n")
        f.write(report_text)

    print(f"\n\n{'='*60}")
    print(f"  Rapport sauvegardé : {report_path}")
    print(f"  Tokens utilisés    : {final_message.usage.input_tokens} in / {final_message.usage.output_tokens} out")
    print(f"{'='*60}\n")

    return report_path


if __name__ == "__main__":
    if not os.environ.get("ANTHROPIC_API_KEY"):
        print("ERREUR : La variable d'environnement ANTHROPIC_API_KEY n'est pas définie.", file=sys.stderr)
        print("Définissez-la avec : export ANTHROPIC_API_KEY='votre-clé'", file=sys.stderr)
        sys.exit(1)

    run_daily_watch()
