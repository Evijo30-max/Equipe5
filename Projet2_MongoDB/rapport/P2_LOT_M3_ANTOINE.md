# Projet 2 — Texte du lot M3 (à insérer dans le rapport final)

> **Destination :** remplacer les balises `> [LOT M3]` des sections **II.2 / C2-S1**,
> **II.3 / S3** et **II.8 / S8** dans `RAPPORT_FINAL_P2_G5_MODELE.md`.
> **Responsable :** M3 — NGUEGNI ONGOLO ANTOINE · **Relecteur :** M1 — GULLIT
> Livré séparément afin de ne pas modifier le modèle assemblé par M1.

---

## II.2 / C2-S1 — Création de la base `universite_tp` et de la collection `etudiants`

**Responsable : M3 — NGUEGNI ONGOLO ANTOINE** | **Relecteur : M1 — GULLIT**  
**Script :** `Projet2_MongoDB/scripts/P2_01_structure_ANTOINE.js`  
**Preuves :**
- Exécution réelle en aval sur MongoDB 7.0.5 (via le harnais de M5) : `Projet2_MongoDB/captures/P2_M5_import_insertions_output.txt` (création de `etudiants`, application du validateur `$jsonSchema`, acceptation des 6 documents de M5).
- Vérification locale de syntaxe (`node --check`) et de conformité `$jsonSchema` (Python) : `Projet2_MongoDB/captures/P2_01_validation_locale_ANTOINE.txt` (`mongosh` / MongoDB n'étant pas actifs sur ce poste lors de la finalisation ; une capture `mongosh` native avec `db.getCollectionInfos({ name: "etudiants" })` pourra être ajoutée dès démarrage du conteneur `mongodb-tp`).

### Points clés du script idempotent

1. **Bascule explicite :** `db = db.getSiblingDB("universite_tp");` (la base est créée physiquement au premier document ou à la création de la collection).
2. **Création conditionnelle de `etudiants` :** si la collection est absente, appel unique à `db.createCollection("etudiants", schemaEtudiants)` ; si elle existe déjà, mise à jour via `collMod` (`validationLevel: "strict"`, `validationAction: "error"`).
3. **Index unique sur l'identifiant métier :** `db.etudiants.createIndex({ matricule: 1 }, { unique: true, name: "uniq_matricule" })` (idempotent et aligné sur le nom utilisé par M5 dans `P2_02_import_ERIC.js`).
4. **Contrôles finaux intégrés :** affichage de `db.getCollectionInfos({ name: "etudiants" })`, du nom de base active, des collections, du nombre de documents et de la liste des index.

---

## II.3 / S3 — Modélisation du document étudiant

Le modèle retenu est le **contrat unique** entre M3 (structure), M5 (données), M2 (consultations/suppression), M4 (mises à jour) et M1 (vérification C8).

| Bloc | Champs | Obligatoire ? | Contraintes `$jsonSchema` |
|---|---|---|---|
| Racine | `_id` | Auto (`ObjectId`) | Généré automatiquement par MongoDB |
| Racine | `matricule` | **Oui** | `string`, motif `^ETU-[0-9]{4}-[0-9]{4}$`, index unique `uniq_matricule` |
| `identite` | `nom`, `prenoms`, `date_naissance`, `sexe` | `nom`, `prenoms` | `date_naissance` en chaîne `AAAA-MM-JJ`, `sexe ∈ {"M", "F"}` |
| `formation` | `filiere`, `niveau`, `annee`, `ue` | `filiere`, `niveau`, `annee` | `niveau ∈ {"L1","L2","L3","M1","M2"}`, `ue` tableau de `string` |
| `coordonnees` | `email`, `telephone`, `adresse.{ville, quartier}` | `email` | motif e-mail `^[^@\s]+@[^@\s]+\.[^@\s]+$` |
| `certifications` | `[{ nom, date_obtention }]` | Non (S4) | Si présent : tableau d'objets avec `nom` et `date_obtention` |
| `stages` | `[{ entreprise, periode, statut }]` | Non (S4) | Si présent : `entreprise` et `periode` requis, `statut ∈ {"en_cours","termine","annule"}` |
| `pieces_justificatives` | `[{ type, date_depot }]` | Non (S4) | Si présent : tableau d'objets avec `type` et `date_depot` |

> **Note d'harmonisation pour M1 (assemblage) :** le gabarit descriptif initial du rapport mentionnait `prenom`, `date_naissance` en `ISODate` et `adresse.code_postal`. Le schéma effectivement validé et implémenté par M3 puis suivi par M5 et M2 utilise `prenoms`, une chaîne `AAAA-MM-JJ` et `adresse.{ville, quartier}`. M1 est invité à aligner le texte descriptif lors de l'assemblage final.

### Validation positive et négative (`P2_01_validation_locale_ANTOINE.txt`)

- **Syntaxe JS (`node --check`) :** `OK (code 0)`.
- **Validation positive :** les 5 dossiers de `donnees_etudiants.json` (`ETU-2026-0001` à `ETU-2026-0005`) et le dossier de test `ETU-2026-9999` de M5 sont tous **VALIDE**.
- **Tests négatifs :** les 5 cas invalides testés (matricule `TEST-C7-S7`, absence de `coordonnees`, niveau `L4`, e-mail mal formé, statut de stage inconnu) sont tous **REFUSE** par le validateur.

---

## II.8 / S8 — Comparaison document vs relationnel

Le texte argumenté complet est livré dans **`Projet2_MongoDB/rapport/P2_S8_comparaison_ANTOINE.md`** (mis à jour pour aligner `_id` en `ObjectId`, inclure `coordonnees.adresse`, détailler le schéma relationnel normalisé à **7 tables / 6 JOIN**, et corriger les coquilles).

Synthèse :

- **Lecture d'un dossier complet :** `findOne({ matricule: "ETU-2026-0001" })` en MongoDB contre 5 à 7 tables et 4 à 6 `JOIN` en SQL.
- **Hétérogénéité (S4) :** les champs `certifications`, `stages` et `pieces_justificatives` restent absents chez les étudiants non concernés, sans colonnes `NULL` ni migrations `ALTER TABLE`.
- **Limites assumées :** absence de clés étrangères natives, mises à jour de masse sur des libellés dupliqués, coût supérieur des transactions multi-documents. Le modèle document est donc idéal pour les dossiers étudiants centrés sur la consultation, tandis que le relationnel (Projet 1 PostgreSQL) reste préférable pour les opérations strictement transactionnelles et financières.

---

## Relecture croisée — M3 relit M4 (ABBO ALKAMILA, PR #1)

Relecture effectuée sur la branche distante `origin/feat/abbo-m4-livrables` (commit `4a82d4e`, fichier `Projet2_MongoDB/scripts/P2_05_mises_a_jour_ABBO.js`) **sans modifier la branche de M4**.

**Verdict : CORRECTIONS REQUISES avant fusion dans `main` (non compatible avec le socle commun M3/M5/M2).**

Écarts bloquants constatés :

1. **Base ciblée incorrecte :** `db.getSiblingDB("universite")` au lieu de `"universite_tp"` (utilisée par M1, M2, M3 et M5).
2. **Matricules incompatibles avec le jeu M5 et le `$jsonSchema` M3 :** le script cible `ITT3-IR-001`, `ITT3-IR-002`, `ITT3-GL-003` et `ITT3-TEL-004`, absents de `donnees_etudiants.json` et refusés par le motif `^ETU-[0-9]{4}-[0-9]{4}$`. Utiliser les matricules réels de M5 (`ETU-2026-0002`, `ETU-2026-0003`, `ETU-2026-0004`, `ETU-2026-0005`).
3. **Structure des champs optionnels incompatible avec le `$jsonSchema` de M3 :**
   - `certifications` : utilise `{ intitule, organisme, annee }` au lieu des champs requis `{ nom, date_obtention }` ;
   - `stages` : omet le champ requis `periode` et emploie `debut`/`fin` en `new Date(...)` ;
   - `pieces_justificatives` : omet le champ requis `date_depot` (notamment dans le `$push` C6/S6) ;
   - `$push` C6/S6 cible `ue_inscrites` au lieu de `formation.ue` (champ du schéma M3).
4. **Nommage des captures :** les 3 PNG (`p2 avant mise ajour.png`, `p2 apres mise a jour.png`, `p2 mise a jour.png`) contiennent des espaces et ne respectent pas le format officiel `P2_<numéro>_<sujet>_ABBO`.
5. **Livrables encore manquants dans la PR :** texte rédigé `P2_LOT_M4_ABBO.md` (explication du schéma flexible et réponses S4/C6/S6) et support de présentation du Projet 2.

*(Les écarts sur le `$jsonSchema` sont reproduits automatiquement dans la section 5 de `Projet2_MongoDB/captures/P2_01_validation_locale_ANTOINE.txt`.)*

---

**Fichiers livrés par M3 (Projet 2) :**
- `Projet2_MongoDB/scripts/P2_01_structure_ANTOINE.js`
- `Projet2_MongoDB/captures/P2_01_validation_locale_ANTOINE.txt`
- `Projet2_MongoDB/rapport/P2_S8_comparaison_ANTOINE.md`
- `Projet2_MongoDB/rapport/P2_LOT_M3_ANTOINE.md`
