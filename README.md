# Sinea

Clavier à glisser pour macOS : on trace les mots sur le pavé tactile, on relâche, et le texte s'insère dans l'app au premier plan. Une phrase entière peut aussi se tracer d'un seul geste, sans lever le doigt entre les mots.

Une pastille discrète reste en bas de l'écran. Au survol, elle rappelle le raccourci ; au clic ou au raccourci, elle se déploie en clavier. Clic droit sur la pastille : réinsérer un texte récent, réglages, quitter.

## Prérequis

- macOS 26 ou plus récent, Mac avec pavé tactile Force Touch.
- Autorisation dans Réglages Système → Confidentialité et sécurité → **Accessibilité** (« Device Control and Data Access » sur macOS 27.0 à 27.2, « System & App Protection Override » à partir de 27.3) pour coller le texte dans l'app active, reprendre la sélection et immobiliser le pointeur ; sans elle, le texte reste dans le presse-papiers. Sinea n'a pas besoin de la surveillance de l'entrée : ses interceptions d'événements sont actives (elles modifient des événements souris), pas en écoute seule.
- Apple Intelligence activé pour la mise au propre (facultatif).
- Pour construire : Xcode 27.3 (Swift 6.4).

## Construire et lancer

```sh
swift test
Scripts/bundle.sh          # → build/Sinea.app
open build/Sinea.app
```

L'app est signée par défaut avec un certificat local auto-signé (« Sinea Local Signing », créé au premier build dans `~/Library/Keychains/sinea-signing.keychain-db`) : l'empreinte reste stable d'une reconstruction à l'autre et l'autorisation Accessibilité est conservée. `SINEA_SIGNING_IDENTITY="Developer ID Application: …" Scripts/bundle.sh` signe avec une vraie identité.

Les licences (Polar.sh) sont inactives tant qu'aucune organisation n'est configurée : sans elles, ni essai ni rappel. Pour les activer, `Scripts/bundle.sh` écrit dans `Info.plist` ces variables d'environnement si elles sont définies : `SINEA_POLAR_ORGANIZATION_ID` (obligatoire), `SINEA_TRIAL_DAYS` (14 par défaut), `SINEA_PURCHASE_URL`, `SINEA_CUSTOMER_PORTAL_URL` et `SINEA_POLAR_SANDBOX=1` (API de test `sandbox-api.polar.sh`).

Les mises à jour (Sparkle 2) sont inactives tant que le flux n'est pas configuré : sans lui, Sinea ne cherche jamais de mise à jour et le menu « Check for Updates… » n'apparaît pas. Pour les activer, définir `SINEA_UPDATE_FEED_URL` (l'appcast, en `https`) et `SINEA_UPDATE_PUBLIC_KEY` (la clé publique EdDSA de `generate_keys`) avant `Scripts/bundle.sh`, qui les écrit dans `Info.plist` (`SUFeedURL`, `SUPublicEDKey`) et embarque `Sparkle.framework`. `SINEA_FEEDBACK_URL` (une adresse `mailto:` ou une page web) ajoute « Send Feedback… » au menu Sinea. Les nouveautés de chaque version sont dans `Resources/WhatsNew.md`.

`Scripts/check.sh` lance toutes les vérifications de la CI (format, absence de commentaires, compilation sans avertissement, tests, ruff).

### Modèle de langue

Le tracé de phrases entières utilise un modèle de langue français, `Resources/Flow/language-fr.glm` (environ 250 Mo). Il est dérivé de Tatoeba et d'OpenSubtitles et n'est **pas** dans le dépôt : `Scripts/bundle.sh` refuse de construire l'app sans lui et vérifie son empreinte (`language-fr.glm.sha256`). Les tests n'en ont pas besoin, et sans lui l'app fonctionne avec le tracé de phrases désactivé.

Pour le reconstruire, placer le corpus Tatoeba français dans `~/Library/Caches/Sinea/corpora/fra_sentences.tsv` et OpenSubtitles (OPUS) dans `~/Library/Caches/Sinea/corpora/opensubtitles/fr.txt.gz`, puis :

```sh
swift run -c release SineaBench --export-lexicon ~/Library/Caches/Sinea/flow/lexicon-fr.txt
cd Training
uv run python -m flow.lmbuild
uv run python -m flow.prune --threshold -1 -1 1e9 --output ~/Library/Caches/Sinea/flow/language-fr-no4.glm
cp ~/Library/Caches/Sinea/flow/language-fr-no4.glm ../Resources/Flow/language-fr.glm
```

Le modèle livré ne garde que les 2- et 3-grammes. Après un nouvel entraînement, mettre à jour l'empreinte avec `cd Resources/Flow && shasum -a 256 language-fr.glm > language-fr.glm.sha256`. Le détail du pipeline (réseau, données, décodeur) est dans [Training/README.md](Training/README.md).

## Gestes et raccourcis

| Geste ou touche | Effet |
|---|---|
| `⌥ Espace` (réglable) | ouvrir / fermer le clavier |
| glisser à trois doigts vers le bas, n'importe où | ouvrir / fermer le clavier (désactivable) |
| cliquer sur la pastille, ou en dehors du clavier | ouvrir, ou fermer le clavier |
| pointer une lettre, toucher, tracer, lever le doigt | écrit le mot, ou toute la phrase tracée d'un seul geste |
| cliquer (appui physique) sur une touche | tape la touche |
| `⏎`, ou glisser à deux doigts vers le haut | envoie le texte : il s'envole, se met au propre puis s'insère ; le clavier reste ouvert |
| `⌥⏎` | insère sans mise au propre |
| `⇧⏎` | nouvelle ligne |
| `⎋` ou `⌘W` | annule le geste en cours, sinon ferme |
| tapoter à deux doigts | efface la lettre précédente (ou la sélection) |
| tapoter à trois doigts, ou cliquer à deux doigts | efface le mot précédent ; garder les trois doigts posés efface en cascade |
| glisser à deux doigts vers la gauche, `⌘Z` | annuler |
| glisser à deux doigts vers la droite, `⇧⌘Z` | rétablir |
| garder deux doigts posés un instant, puis les déplacer | mode curseur : le curseur flotte sur le texte et se place au relâchement ; garder le clic enfoncé sélectionne |
| cliquer, glisser, double-cliquer dans le texte | placer le curseur, sélectionner, sélectionner un mot (ses autres lectures s'affichent, le retracer le remplace) |
| `espace` quand une suite grise suit le curseur | accepte la complétion |
| `espace` deux fois | point final |
| `⇥` / `⇧⇥` | proposition suivante / précédente pour le dernier mot |
| `⌫` juste après un mot glissé | efface le mot entier |
| `⌫` du clavier à l'écran, ou tracé qui part de `⌫` | efface le mot précédent |
| flèches avec `⌥`, `⌘`, `⇧` ; `⌃A`, `⌃E`, `⌃K`, `⌥⌫`, `⌘⌫`, `⌦`… | raccourcis d'édition habituels de macOS |
| `⌘A`, `⌘C`, `⌘X`, `⌘V` | tout sélectionner, copier (la sélection ou tout le texte), couper, coller |

## Fonctionnement

- **Suggestions** : pendant un tracé, la barre montre les mots candidats ; juste après, les autres lectures si la reconnaissance a hésité, sinon le mot suivant probable. La touche `?` s'allume quand la phrase est une question.
- **Langues** : français et anglais restent chargés ; quand une phrase est reconnue dans l'autre langue, le décodeur, les majuscules, la ponctuation et les prédictions basculent. La disposition du clavier (AZERTY ou QWERTY) ne change pas. Le tracé de phrases entières est réservé au français en AZERTY.
- **Mise au propre** : à chaque envoi, le modèle local d'Apple Intelligence ajoute la ponctuation et les majuscules, corrige les accents et retire les hésitations et les répétitions. Tous les autres mots restent ceux que tu as tracés : un mot qu'il remplacerait, ajouterait ou retirerait est remis tel quel. Sans réponse après 4 s, le texte part tel quel.
- **Sélection** : si du texte est sélectionné dans l'app à l'ouverture, il est repris pour être retravaillé puis remplace la sélection.
- **Mémoire** : un mot glissé puis corrigé est retenu pour ce tracé ; les mots personnels et les snippets se règlent dans les réglages.
- **Insertion** : le texte est collé puis le presse-papiers est restauré.

### S'entraîner

La page **Practice** du hub (aussi dans le menu de Sinea) apprend à tracer une phrase entière d'un seul geste. **Start Practice** ouvre le clavier avec une phrase de `Resources/Phrases/fr.txt` ; on la trace sans lever le doigt, et dès que la lecture se pose, Sinea compare mot à mot : les mots bien lus passent à l'encre normale, les mots mal lus ou oubliés sont soulignés en ambre, et la barre sous le texte donne le verdict (« Perfect » ou « 5 of 7 words »), la vitesse en mots par minute et, si la place le permet, ce que Sinea a lu à la place. Une phrase parfaite donne un léger retour haptique. Tracer à nouveau remplace l'essai ; glisser à deux doigts vers le haut garde l'essai et passe à la phrase suivante (ou la saute si rien n'est tracé), vers le bas revient à la précédente, `⌫` efface le tracé. La session reprend là où la précédente s'est arrêtée.

La page montre ensuite la précision et la vitesse de la dernière session (les essais séparés de moins de 30 minutes), le nombre de phrases réussies sans faute au moins une fois, la série de jours d'entraînement, et les dernières phrases avec leurs mots mal lus soulignés. Le retour mot à mot demande le modèle de langue (voir plus haut) ; sans lui, les essais sont enregistrés sans verdict. Les phrases n'existent qu'en français, et le mode demande que « Keep traces and sent texts » soit activé ; sinon la page et la pastille en donnent la raison.

Chaque phrase tracée est aussi gardée dans `phrases.jsonl`. Réglages → Privacy & Data → **Help improve Sinea** → **Export Recordings…** enregistre un `.jsonl` qui ne contient que ces phrases imposées, à partager pour améliorer le tracé de phrases entières (voir [Training/README.md](Training/README.md)). Rien ne quitte le Mac sans cet export.

## Données et vie privée

Tout reste sur le Mac. Sinea n'envoie rien sur le réseau.

- `~/Library/Application Support/Sinea/` : `traces.jsonl` (chaque tracé et le mot gardé), `flows.jsonl` (phrases tracées d'un seul geste et texte envoyé), `sends.jsonl` (textes envoyés avant et après correction), `phrases.jsonl` (phrases tracées dans Practice, avec leur geste), `personal.json` (mots et tracés appris), `activity.json` (totaux par jour : mots, envois, temps actif, corrections ; jamais de texte), `practice.json` (progression de Practice : pour chaque essai, la date, la phrase, la précision, les mots par minute, la durée du geste et les mots mal lus ; les 5 000 derniers essais). Au premier lancement, `activity.json` est reconstitué à partir de `sends.jsonl` s'il existe.
- Réglages, historique (« Insert Again ») et totaux depuis toujours sont dans les préférences de l'app.
- Les données sont rangées en quatre catégories, effaçables séparément : **apprentissage** (`personal.json`), **enregistrements** (`traces`, `flows`, `sends`, `phrases`), **historique** (« Insert Again ») et **statistiques** (totaux et `activity.json`). « Erase Traces and Measurements » efface l'apprentissage et les enregistrements, « Reset Statistics » les statistiques, « Clear History » l'historique. La progression de Practice (`practice.json`) s'efface à part avec « Practice progress → Reset… », sans toucher aux enregistrements ; « Erase All… » efface tout.
- « Keep my traces and typing measurements » désactivé : Sinea n'apprend plus rien (ni mots, ni enchaînements, ni tracés retenus), n'écrit plus aucun journal et Practice devient indisponible. Ce qui a déjà été appris reste utilisé jusqu'à ce qu'on l'efface. Les statistiques (des compteurs, sans texte) et l'historique « Insert Again » continuent, chacun avec sa propre commande d'effacement.

## Bancs de mesure

- **Vitesse** : `Bench/index.html` s'ouvre dans un navigateur et mesure n'importe quelle méthode de saisie sur des phrases imposées (mots par minute, erreurs, effacements, progression). Importer `sends.jsonl` ajoute les erreurs de Sinea avant correction.
- **Décodage** : `swift run -c release SineaBench` compare le décodage mot par mot et le décodage de phrase sur des tracés simulés et enregistrés (il attend le corpus Tatoeba ci-dessus ; `--tune`, `--failures`, `--phrases N`). `--flow <modèle>`, `--flow-tune <modèle>` et `--flow-revise <modèle>` mesurent le tracé de phrases entières ; `<modèle>` est le nom d'un `.mlpackage` de `~/Library/Caches/Sinea/flow`, pas un chemin. Les variables d'environnement du banc sont listées dans [AGENTS.md](AGENTS.md).
- **Tracés réels** : `SINEA_TRACES=~/Library/Application\ Support/Sinea/traces.jsonl swift test --filter reportsAccuracy` mesure le décodeur sur ses propres gestes.

## Code

L'organisation du code, les conventions et les commandes de développement sont décrites dans [AGENTS.md](AGENTS.md). Les lexiques sont générés par `swift Scripts/build-lexicons.swift` ; les licences des données tierces sont dans [NOTICE.md](NOTICE.md).

Les contacts du pavé tactile (lever du doigt, tapotements et glissers à plusieurs doigts) sont lus via le framework privé `MultitouchSupport`, chargé dynamiquement : macOS ne transmet pas ces contacts à une app inactive. Le tracé lui-même suit le pointeur.

## Licence

Le code de Sinea est publié sous la [PolyForm Noncommercial 1.0.0](LICENSE) : il peut être lu, étudié, modifié et utilisé à des fins non commerciales ; tout usage commercial est réservé. Les données tierces gardent leur propre licence, détaillée dans [NOTICE.md](NOTICE.md).
