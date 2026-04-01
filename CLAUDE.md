# Veille IA Quotidienne

Ce projet contient une tâche planifiée de veille sur les actualités IA, exécutée tous les jours à **08h00** via Claude Code CLI.

## Commande manuelle

Pour lancer la veille immédiatement :

```bash
bash ~/Sandbox/run_daily_news.sh
```

Ou directement via Claude Code :

```bash
claude --dangerously-skip-permissions -p "Effectue la veille IA du jour" --cwd ~/Sandbox
```

## Ce que couvre la veille

1. **Claude Code** — nouvelles fonctionnalités, mises à jour du CLI/IDE
2. **Claude & Anthropic** — nouveaux modèles, annonces produits, recherches publiées
3. **Grosses actualités IA** — OpenAI, Google DeepMind, Meta AI, Mistral, régulation...

## Rapports

Les rapports quotidiens sont sauvegardés dans :

```
~/Sandbox/rapports/veille_ia_YYYY-MM-DD.txt
~/Sandbox/rapports/cron_YYYY-MM-DD.log   ← logs d'exécution cron
```

## Musique de fin

À la fin de chaque veille, le fichier audio suivant est joué :

```
~/Desktop/tâches planifiées/scooby.waw
```

## Instructions pour Claude

Quand tu effectues la veille :
1. Utilise l'outil `web_search` pour trouver les actualités du jour
2. Structure le rapport en 3 sections (Claude Code / Anthropic / IA générale)
3. Pour chaque actualité : titre, source, date, résumé en 2-3 phrases
4. Sauvegarde le résultat dans `rapports/veille_ia_YYYY-MM-DD.txt`
5. Annonce le nombre d'actualités trouvées par catégorie
