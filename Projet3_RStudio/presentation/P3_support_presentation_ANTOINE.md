# Support de présentation — Projet 3 (Analyse de données sous RStudio)

**Préparé par M3 — NGUEGNI ONGOLO ANTOINE** · ITT3-IR Groupe 2 · Soutenance Projet 3  
**Cas d'étude :** CamerDigital (120 clients synthétiques, 12 variables) · **Module spécifique Groupe 2 :** Interprétation approfondie de l'ACP

> Format diaporama en Markdown : chaque séparateur `---` correspond à une diapositive.
> Les lignes « À DIRE » fournissent des notes d'orateur accessibles.
> Les éléments relevant du lot **M4 (Partie C + Module G2)** sont marqués `[En attente du lot M4]` afin de ne citer aucun chiffre non livré.

---

## 1. Contexte et objectifs — CamerDigital

- **Problématique :** mieux comprendre les usages et la satisfaction d'un échantillon de **120 clients** fictifs pour adapter les offres numériques.
- **Chaîne d'analyse en 4 volets :**
  1. **Partie A (M1 + M2) :** préparation des données et **ACP normée** sur 7 variables quantitatives.
  2. **Partie B (M3) :** **AFC** sur `Categorie_socioprofessionnelle × Satisfaction`.
  3. **Partie C + Module G2 (M4) :** **ACP + K-means** et interprétation approfondie (contributions, `cos²`, robustesse).
  4. **Partie D (M5) :** **AFC + K-means** sur les modalités socioprofessionnelles.

**À DIRE :** « Notre objectif n'est pas de deviner des profils au hasard, mais de partir d'un même jeu de données nettoyé une seule fois, puis d'en extraire des tendances chiffrées avec prudence. »

---

## 2. Mise en route et préparation unique (M1 — `P3_00_preparation_GULLIT.R`)

- **Jeu brut :** `120 × 12`, `0` doublon, **`6` valeurs manquantes** (5 quantitatives + 1 qualitative).
- **Imputations retenues (`set.seed(2026)`) :**
  - `Volume_donnees_Go_mois` (2 NA) → médiane **26,5 Go** ;
  - `Depenses_FCFA_mois` (2 NA) → médiane **14 200 FCFA** ;
  - `Nb_reclamations_mois` (1 NA) → médiane **1** ;
  - `Ville` (1 NA) → mode **Douala** (43/119).
- **Sortie commune unique :** `donnees_prep.rds` (`120 × 12`, `0` NA) et `X_quant_prep.rds` (`120 × 7`).

**À DIRE :** « Toute l'équipe travaille sur le même fichier `donnees_prep.rds`. Sinon, les analyses A, B, C et D ne seraient plus comparables entre elles. »

---

## 3. Partie A — Pourquoi une ACP normée ? (M2 — A3 & A4)

- **Centrage-réduction indispensable (`scale.unit = TRUE`) :** l'écart-type varie de **0,96** (`Nb_reclamations_mois`) à **4 790** (`Depenses_FCFA_mois`). Sans réduction, les dépenses écraseraient les autres variables.
- **Critère de Kaiser (valeur propre > 1) — 3 axes retenus (67,0 % d'inertie) :**

| Axe | Valeur propre | % variance | % cumulé |
|---|---:|---:|---:|
| Dim 1 | **2,006** | 28,7 % | 28,7 % |
| Dim 2 | **1,658** | 23,7 % | 52,3 % |
| Dim 3 | **1,023** | 14,6 % | **67,0 %** |
| Dim 4 | 0,916 | 13,1 % | 80,1 % |

- Réserve : l'axe 3 (`1,023`) est proche du seuil `1` ; le plan 1-2 n'affiche que **52,3 %** de l'inertie.

**À DIRE :** « Réduire les variables met tout le monde sur la même échelle. On garde trois axes qui résument deux tiers de l'information, tout en sachant que le troisième est fragile. »

---

## 4. Partie A — Lecture des axes et conclusions ACP (M2 — A5 à A7)

- **Axe 1 — Intensité d'usage numérique :** `Heures_connexion` (Ctr **37,2 %**), `Volume_donnees` (**36,3 %**), `Depenses` (**16,9 %**).
  - Extrême droite : **5,8 h/j · 58,8 Go · 19 150 FCFA** ; extrême gauche : **0,6 h/j · 4,7 Go · 9 810 FCFA**.
- **Axe 2 — Âge, ancienneté et dépenses :** `Age` (**31,1 %**), `Depenses` (**18,4 %**), `Anciennete` (**14,8 %**).
- **Axe 3 — Nombre de services :** `Nb_services` (**68,2 %**).
- **Prudence :** `Anciennete` (`cos² = 0,27`) et `Nb_reclamations` (`0,44`) sont mal représentés ; 32 clients sur 120 ont un `cos² < 0,3` sur le plan 1-2.
- **Pistes métier :** offres data différenciées selon l'usage (axe 1) et offres de fidélité/services pour les clients plus âgés et anciens (axe 2).

**À DIRE :** « On voit un continuum plutôt que des cases nettes : les gros consommateurs d'un côté, les usages légers de l'autre, et un axe fidélité/âge qui ne se confond pas avec le volume data. »

---

## 5. Partie B — Tableau de contingence et profils (M3 — B1 & B2)

| Catégorie | Faible | Moyenne | Elevee | Total | % Faible | % Elevee |
|---|---:|---:|---:|---:|---:|---:|
| Entrepreneur | 11 | 8 | 4 | 23 | **47,8 %** | 17,4 % |
| Etudiant | 5 | 15 | 9 | 29 | 17,2 % | **31,0 %** |
| Fonctionnaire | 7 | 13 | 5 | 25 | 28,0 % | 20,0 % |
| Salarie_prive | 11 | 24 | 8 | 43 | 25,6 % | 18,6 % |
| **Total** | **34** | **60** | **26** | **120** | *28,3 %* | *21,7 %* |

*Visuels : `captures/P3_B1_tableau_contingence.png` et `captures/P3_B2_profils.png`.*

**À DIRE :** « En lecture brute, presque un entrepreneur sur deux déclare une satisfaction faible (47,8 %), contre moins d'un étudiant sur cinq (17,2 %). Vérifions maintenant si cet écart résiste aux tests statistiques. »

---

## 6. Partie B — AFC, inertie et test du Chi-2 (M3 — B3 & B4)

- **2 axes seulement** ($\min(4-1,\, 3-1) = 2$) : **Dim 1 = 84,11 %** (`0,0521`) · **Dim 2 = 15,89 %** (`0,0098`) → **100 %** de l'inertie totale (`Phi² = 0,0620`).
- **Lecture de la carte factorielle (`P3_B4_biplot.png`) :**
  - **Axe 1 :** oppose `Entrepreneur` (`+0,43`) / `Faible` (`+0,36`) à `Etudiant` (`−0,26`) / `Elevee` (`−0,18`).
  - **Axe 2 :** nuance légèrement `Elevee` (`+0,17`) face à `Moyenne` (`−0,08`) et `Salarie_prive` (`−0,10`).
- **Test global du Chi-2 :** **`Chi² = 7,4395` · `ddl = 6` · `p = 0,2821`** (simulée : `0,2947`) · **V de Cramér = `0,1761`** · 1 effectif théorique `< 5` (`4,98`).

**À DIRE :** « Le plan affiche 100 % de l'information du tableau, ce qui rend la carte lisible. Mais le test du Chi-2 dit que l'association globale n'est pas significative au seuil de 5 % : c'est une tendance, pas une preuve. »

---

## 7. Partie B — Qualité (`cos²`), contributions et prudence (M3 — B5 & B6)

- **Contributions majeures à l'axe 1 :** `Entrepreneur` (**67,2 %**), `Etudiant` (**30,9 %**), et `Faible` (**71,2 %**).
- **`cos²` sur l'axe 1 :** `Entrepreneur` (**0,968**) et `Etudiant` (**0,788**) sont bien représentés ; **`Fonctionnaire` (`0,006`)** et **`Salarie_prive` (`0,201`)** ne doivent **pas** être interprétés sur cet axe.
- **Résidu standardisé ajusté notable :** `(Entrepreneur, Faible) = +2,31` (seule cellule au-delà de ±1,96).
- **Conclusion prudente (B6) :** **association ≠ causalité** — échantillon modeste (`n = 120`, 23 entrepreneurs), test global non significatif, et facteurs confondants non contrôlés (âge, dépenses, réclamations, abonnement).

*Visuel : `captures/P3_B5_cos2_contrib.png`.*

**À DIRE :** « On évite deux pièges : sur-interpréter une catégorie collée au centre comme les fonctionnaires, et croire qu'être entrepreneur *cause* l'insatisfaction. »

---

## 8. Partie C — ACP + K-means (M4 — C1 à C5)

- **Objectif :** regrouper les 120 clients à partir des coordonnées issues de `res_acp.rds` (sans jamais inclure `ID_Client`).
- **Méthode :** K-means avec `set.seed(2026)` et plusieurs initialisations (`nstart`), choix du nombre de groupes `k` (`2` à `6`) par silhouette moyenne.
- **Résultats finaux et profils nommés :** **`[En attente du lot M4 — P3_03_acp_kmeans_ABBO.R]`**

**À DIRE :** « Cette diapositive sera complétée dès réception des sorties et graphiques validés de M4, sur la base des 3 axes transmis par M2. »

---

## 9. Module Spécifique Groupe 2 — Interprétation approfondie de l'ACP (M4, binôme M2)

- **Rôle du module G2 :** aller au-delà du cercle des corrélations pour évaluer la **robustesse** des interprétations.
- **4 contrôles attendus :**
  1. Classement décroissant des contributions par axe (top 3 variables structurantes).
  2. Seuil de `cos²` des variables : **robuste** (`> 0,5`) vs **prudent** (`0,2 à 0,5`).
  3. `cos²` des individus croisés avec `Ville` et `Type_abonnement`.
  4. Sensibilité aux **6 valeurs imputées** lors de la préparation A2.
- **Tableaux et graphiques annotés :** **`[En attente du lot M4]`**

**À DIRE :** « L'idée du module spécifique est d'expliquer honnêtement ce qui est solide dans notre ACP et ce qui doit être présenté avec réserve. »

---

## 10. Partie D — AFC + K-means (M5 — D1 à D5)

- **Entrée :** `res_afc.rds` produit par M3 (`P3_02_afc_ANTOINE.R`), validé à l'identique par rejeu croisé.
- **Choix de `k` (`set.seed(2026)`, `nstart = 50`) :** `k = 2` (silhouette **0,4327**) retenu face à `k = 3` (`0,3777`).

| Catégorie | Groupe | Silhouette individuelle | % Faible | % Elevee |
|---|---:|---:|---:|---:|
| Entrepreneur | **1** | 0,0000 *(singleton)* | **47,8 %** | 17,4 % |
| Etudiant | **2** | 0,5447 | 17,2 % | 31,0 % |
| Fonctionnaire | **2** | 0,5673 | 28,0 % | 20,0 % |
| Salarie_prive | **2** | 0,6188 | 25,6 % | 18,6 % |

- **Apport :** transforme la carte AFC en groupes reproductibles et explicites.
- **Limites :** seulement **4 points** à classer (tendance, pas segmentation robuste) ; l'algorithme ignore les effectifs et la significativité statistique.

*Visuels : `captures/P3_D1_eig_axes.png`, `captures/P3_D1_D2_carte_afc.png`, `captures/P3_D3_kmeans_groupes.png`.*

**À DIRE :** « Le K-means confirme visuellement que les entrepreneurs se détachent sur l'axe 1, mais classer 4 catégories seulement ne remplace jamais le tableau de contingence ni le test du Chi-2. »

---

## 11. Conclusion générale et limites

- **Sur les variables quantitatives (A & C) :** l'usage numérique (`Heures`, `Volume`) et le profil socio-financier (`Age`, `Depenses`, `Anciennete`) structurent les deux premiers axes de l'ACP (52,3 %).
- **Sur les variables qualitatives (B & D) :** contraste visuel `Entrepreneur` (`Faible`) vs `Etudiant` (`Elevee`), **non significatif globalement** (`p = 0,2821`).
- **Limites transversales à retenir :**
  - échantillon réduit (`n = 120`) et données **synthétiques** ;
  - **6 valeurs imputées** lors de la préparation ;
  - perte d'information liée à la projection sur 2 axes ;
  - **aucune relation causale** ne peut être démontrée par ces méthodes descriptives.

**À DIRE :** « Retenez une règle simple : la data science exploratoire aide à poser de bonnes hypothèses métier, mais il faut des données réelles plus volumineuses et des modèles contrôlés avant d'affirmer une causalité. »

---

## 12. Questions ? — État des livrables Projet 3

- **Livrés et vérifiés :** M1 (`P3_00` + `donnees_prep.rds`), M2 (`P3_01` + `res_acp.rds`), M3 (`P3_02` + `res_afc.rds` + 5 graphiques + présent diaporama), M5 (`P3_04` + 3 graphiques + conclusion).
- **En attente :** lot **M4** (Partie C + Module Spécifique G2) et assemblage final par **M1**.
