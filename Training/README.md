# Flow : décodeur de phrases tracées d'un seul trait

Pipeline d'entraînement du mode Flow : un trait continu sur le clavier devient une phrase, sans lever le doigt entre les mots.

## Principe

1. **Réseau** (`flow/model.py`) : un encodeur convolutif avec deux couches d'attention lit le trait rééchantillonné tous les 0,1 touche et donne, toutes les 4 positions, la probabilité de chaque touche (sortie CTC, 26 touches + blanc). Les lettres doublées et la lettre partagée entre deux mots ne sont émises qu'une fois.
2. **Décodeur** (`flow/decode.py`, porté en Swift dans `Sources/SineaFlow`) : recherche en faisceau dans l'arbre des mots du lexique, qui décide lui-même où finit chaque mot, avec un modèle de langue n-grammes.
3. **Modèle de langue** (`flow/lmbuild.py`, format dans `flow/language.py`) : comptes sur Tatoeba et OpenSubtitles, format binaire `GLM1` projeté en mémoire par l'app ; `flow/prune.py` retire les n-grammes que le repli prédit déjà.
4. **Données** (`flow/synth.py`, `flow/data.py`) : phrases synthétiques calibrées sur tes tracés réels (`flow/calibrate.py`, `flow/compare.py`), dont une partie des mots remplacés par tes vrais tracés de mots.

## Tes tracés réels

- `flow/repair.py` repère les phrases dont le tracé ne correspond pas au texte (fin oubliée, mot sauté) en comparant, pour chaque variante raccourcie, la probabilité d'alignement du réseau ; les réparations sûres vont dans `repairs.json`.
- Les phrases sont réparties d'après leur rang dans `Resources/Phrases/fr.txt` : rang mod 5 = 0 pour le test, 1 pour la validation, le reste pour l'entraînement (`--recorded`).
- `flow/evaluate.py` mesure un point de contrôle sur la validation avec le décodeur Python.
- Le banc Swift règle les poids du décodeur sur la validation et les mesure sur le test : `SineaBench --flow-tune FlowDecoder.mlpackage` écrit `FlowDecoder.json`, à copier dans `Resources/Flow/weights.json`.

## Commandes

```sh
swift run -c release SineaBench --export-lexicon ~/Library/Caches/Sinea/flow/lexicon-fr.txt
cd Training
uv run python -m flow.train --name v2 --steps 30000 --real 0.3 --dropout 0.15
uv run python -m flow.export --name v2-best
uv run python -m flow.lmbuild
cd .. && swift run -c release SineaBench --flow FlowDecoder.mlpackage --failures
```

`--flow`, `--flow-tune` et `--flow-revise` prennent le nom d'un modèle de `~/Library/Caches/Sinea/flow`, pas un chemin.

Les fichiers de travail vont dans `~/Library/Caches/Sinea/flow` ; le modèle retenu (`FlowDecoder.mlpackage`, `keyboard.json`, `language-fr.glm`) se copie ensuite dans `Resources/Flow`. Les phrases de `Resources/Phrases/fr.txt` sont exclues de l'entraînement et du modèle de langue : elles servent de test.
