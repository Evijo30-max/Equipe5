# Projet 3 — Texte du lot M3 : Partie B — AFC (B1 à B6)

> **Destination :** remplacer la balise `> [LOT M3 - Partie B]` de la section
> **5 — Partie B** dans `RAPPORT_FINAL_P3_G2_MODELE.md`.
> **Responsable :** M3 — NGUEGNI ONGOLO ANTOINE · **Relecteur :** M5 — EVINA MBAHO ERIC
> Livré séparément afin de ne pas modifier le modèle assemblé par M1.

---

## Partie B — Analyse Factorielle des Correspondances (B1 à B6)

**Responsable : M3 — NGUEGNI ONGOLO ANTOINE** | **Relecteur : M5 — EVINA MBAHO ERIC**  
**Script :** `Projet3_RStudio/scripts/P3_02_afc_ANTOINE.R` (corrigé et exécuté sous R 4.6.1 avec `FactoMineR 2.18` et `factoextra 2.2.0`)  
**Sortie transmise à M5 :** `Projet3_RStudio/scripts/res_afc.rds` (1 293 octets)  
**Preuves :** `captures/P3_02_afc_ANTOINE_output.txt`, `captures/P3_B1_tableau_contingence.png`, `captures/P3_B2_profils.png`, `captures/P3_B3_inertie.png`, `captures/P3_B4_biplot.png`, `captures/P3_B5_cos2_contrib.png`.

### B1 — Tableau de contingence `Categorie_socioprofessionnelle × Satisfaction`

Données issues exclusivement de `donnees_prep.rds` (M1 : 120 clients, 0 NA).

| Catégorie | Faible | Moyenne | Elevee | Total ligne |
|---|---:|---:|---:|---:|
| **Entrepreneur** | 11 | 8 | 4 | **23** |
| **Etudiant** | 5 | 15 | 9 | **29** |
| **Fonctionnaire** | 7 | 13 | 5 | **25** |
| **Salarie_prive** | 11 | 24 | 8 | **43** |
| **Total colonne** | **34** | **60** | **26** | **120** |

Figure : `captures/P3_B1_tableau_contingence.png`.

### B2 — Profils lignes et profils colonnes

**Profils lignes (%)** — répartition de la satisfaction au sein de chaque catégorie :

| Catégorie | Faible (%) | Moyenne (%) | Elevee (%) | Total |
|---|---:|---:|---:|---:|
| Entrepreneur | **47,8** | 34,8 | 17,4 | 100,0 |
| Etudiant | 17,2 | 51,7 | **31,0** | 100,0 |
| Fonctionnaire | 28,0 | 52,0 | 20,0 | 100,0 |
| Salarie_prive | 25,6 | **55,8** | 18,6 | 100,0 |
| *Profil moyen* | *28,3* | *50,0* | *21,7* | *100,0* |

**Profils colonnes (%)** — répartition des catégories au sein de chaque niveau de satisfaction :

| Catégorie | Faible (%) | Moyenne (%) | Elevee (%) | Poids marginal (%) |
|---|---:|---:|---:|---:|
| Entrepreneur | **32,4** | 13,3 | 15,4 | 19,2 |
| Etudiant | 14,7 | 25,0 | **34,6** | 24,2 |
| Fonctionnaire | 20,6 | 21,7 | 19,2 | 20,8 |
| Salarie_prive | 32,4 | **40,0** | 30,8 | 35,8 |

**Interprétation :** comparés au profil moyen (28,3 % de satisfaction faible, 50,0 % moyenne, 21,7 % élevée), les **Entrepreneurs** sont sur-représentés dans la satisfaction `Faible` (47,8 % en profil ligne ; 32,4 % des insatisfaits alors qu'ils ne pèsent que 19,2 % de l'échantillon). Les **Étudiants** sont à l'opposé sur-représentés dans `Elevee` (31,0 % ; 34,6 % des très satisfaits pour 24,2 % de l'échantillon). Les **Fonctionnaires** et **Salariés privés** restent proches du profil moyen, avec une légère dominante de satisfaction `Moyenne` (52,0 % et 55,8 %).

Figure : `captures/P3_B2_profils.png`.

### B3 — AFC, inertie expliquée et test d'indépendance du Chi-2

Un tableau 4 × 3 possède au maximum $\min(4-1,\, 3-1) = 2$ axes factoriels non nuls.

| Axe | Valeur propre | % d'inertie | % cumulé |
|---|---:|---:|---:|
| **Dim 1** | **0,052146** | **84,11 %** | **84,11 %** |
| **Dim 2** | **0,009850** | **15,89 %** | **100,00 %** |

- **Inertie totale ($\Phi^2 = \chi^2 / n$) :** `0,061996` (faible intensité globale de liaison).
- **Test du Chi-2 d'indépendance :** $\chi^2 = 7{,}4395$, `ddl = 6`, **`p = 0,2821`** (et `p simulée = 0,2947` avec `B = 10 000`, graine `2026`).
- **V de Cramér :** `0,1761` (association faible).
- **Alerte sur les conditions d'application :** 1 cellule présente un effectif théorique légèrement inférieur à 5 — `(Entrepreneur, Elevee)` = **4,98**.
- **Choix des axes :** le seuil moyen vaut `0,030998` (50 % d'inertie). L'axe 1 concentre à lui seul **84,11 %** de l'inertie, et le plan (1, 2) restitue **100 %** de l'information du tableau de contingence.

Figure : `captures/P3_B3_inertie.png`.

### B4 — Interprétation des axes et carte factorielle

Coordonnées factorielles :

| Modalité | Type | Dim 1 (84,1 %) | Dim 2 (15,9 %) |
|---|---|---:|---:|
| Entrepreneur | Ligne | **+0,4276** | +0,0773 |
| Etudiant | Ligne | **−0,2581** | +0,1338 |
| Fonctionnaire | Ligne | −0,0036 | −0,0459 |
| Salarie_prive | Ligne | −0,0526 | −0,1049 |
| Faible | Colonne | **+0,3619** | +0,0131 |
| Moyenne | Colonne | −0,1284 | −0,0821 |
| Elevee | Colonne | −0,1770 | **+0,1723** |

- **Axe 1 (84,11 % de l'inertie) :** oppose la satisfaction **`Faible`** (`+0,3619`, côté droit) aux satisfactions **`Moyenne`** (`−0,1284`) et **`Elevee`** (`−0,1770`, côté gauche). Sur cet axe, **`Entrepreneur`** (`+0,4276`) se situe nettement du côté de `Faible`, à l'opposé d'**`Etudiant`** (`−0,2581`).
- **Axe 2 (15,89 % de l'inertie) :** sépare plus légèrement **`Elevee`** (`+0,1723`, en haut, du côté d'`Etudiant`) de **`Moyenne`** (`−0,0821`, en bas, proche de `Salarie_prive` `−0,1049` et `Fonctionnaire` `−0,0459`).

Figure : `captures/P3_B4_biplot.png`.

### B5 — Effectifs marginaux, contributions, cos² et résidus

Le plan (1, 2) restituant 100 % de l'inertie, la somme `cos²(Dim 1) + cos²(Dim 2)` vaut `1` pour chaque modalité.

| Modalité | Effectif | Poids (%) | cos² Dim 1 | cos² Dim 2 | Ctr Dim 1 (%) | Ctr Dim 2 (%) |
|---|---:|---:|---:|---:|---:|---:|
| Entrepreneur | 23 | 19,2 | **0,968** | 0,032 | **67,22** | 11,62 |
| Etudiant | 29 | 24,2 | **0,788** | 0,212 | **30,88** | **43,91** |
| Fonctionnaire | 25 | 20,8 | 0,006 | **0,994** | 0,01 | 4,46 |
| Salarie_prive | 43 | 35,8 | 0,201 | **0,799** | 1,90 | **40,01** |
| *Faible* | 34 | 28,3 | **0,999** | 0,001 | **71,18** | 0,49 |
| *Moyenne* | 60 | 50,0 | **0,710** | 0,290 | 15,80 | **34,20** |
| *Elevee* | 26 | 21,7 | **0,513** | 0,487 | 13,02 | **65,31** |

- **Axe 1** (seuils moyens : 25 % pour les lignes, 33,3 % pour les colonnes) est presque entièrement construit par **`Entrepreneur`** (67,22 %) et **`Etudiant`** (30,88 %) — soit **98,10 %** à eux deux — et côté colonnes par **`Faible`** (71,18 %).
- **Axe 2** est surtout porté par **`Etudiant`** (43,91 %) et **`Salarie_prive`** (40,01 %), et côté colonnes par **`Elevee`** (65,31 %) et **`Moyenne`** (34,20 %).
- **Prudence liée aux `cos²` :** `Fonctionnaire` (`cos² Dim 1 = 0,006`) et `Salarie_prive` (`cos² Dim 1 = 0,201`) ne doivent **pas** être interprétés sur l'axe 1. `Entrepreneur` reste la catégorie ayant le plus faible effectif (`n = 23`).
- **Résidus standardisés ajustés du Chi-2 :** seul `(Entrepreneur, Faible)` atteint `+2,31` (légèrement au-dessus de `+1,96` à titre local) ; tous les autres résidus sont compris entre `−1,62` et `+1,41`.

Figure : `captures/P3_B5_cos2_contrib.png`.

### B6 — Conclusion prudente (association ≠ causalité)

1. L'AFC décrit une **tendance visuelle** sur l'échantillon `n = 120` : les **Entrepreneurs** présentent davantage de satisfaction `Faible` (47,8 %, résidu ajusté `+2,31`) que les **Étudiants** (17,2 %, avec 31,0 % de satisfaction `Elevee`).
2. Cependant, le **test global d'indépendance du Chi-2 n'est pas significatif au seuil de 5 %** (`Chi² = 7,4395`, `ddl = 6`, `p = 0,2821`, `p simulée = 0,2947`, `V de Cramér = 0,1761`) : l'écart observé peut être compatible avec le hasard d'échantillonnage sur un jeu synthétique de 120 clients (23 à 43 individus par catégorie, une cellule théorique à `4,98 < 5`).
3. **Une association n'est pas une causalité :** même si la liaison était confirmée sur un plus grand échantillon, rien ne permettrait d'affirmer que le statut socioprofessionnel *cause* le niveau de satisfaction. D'autres facteurs non contrôlés dans ce tableau bivarié (âge, ancienneté, volume de données, dépenses, nombre de réclamations, type d'abonnement, ville) peuvent expliquer ces différences.

---

## Relecture croisée — M3 relit M5 (EVINA MBAHO ERIC)

Rejeu de `P3_04_afc_kmeans_ERIC.R` effectué dans un dossier isolé avec le vrai objet `scripts/res_afc.rds` produit par `P3_02_afc_ANTOINE.R` (et non plus en mode reconstruction) :

| Vérification | Résultat |
|---|---|
| Source chargée par `P3_04` | `Source : res_afc.rds fourni par M3 (objet original).` |
| Inertie axes 1-2 | `dim 1 = 0,0521 (84,112 %)`, `dim 2 = 0,0098 (15,888 %)`, cumul `100 %` — **identique** à `P3_M5_afc_kmeans_output.txt`. |
| Coordonnées & cos² lignes/colonnes | **Identiques** à 4 décimales près. |
| K-means (`set.seed(2026)`, `nstart = 50`) | `k = 2` (silhouette `0,4327`, groupes `1` = `Entrepreneur`, `2` = `Fonctionnaire, Salarie_prive, Etudiant`) ; `k = 3` (silhouette `0,3777`) — **identique**. |
| Point signalé dans `P3_LOT_M5_ERIC.md` | Le script `P3_02_afc_ANTOINE.R` est désormais corrigé, exécuté et `res_afc.rds` est livré ; le commentaire de M5 sur l'absence de `res_afc.rds` pourra être retiré par M1 à l'assemblage. |

**Avis M3 sur le lot M5 :** **VALIDÉ** — reproductible à l'identique avec le vrai `res_afc.rds`. En revanche, M3 recommande de mentionner aussi dans la synthèse finale le caractère **non significatif du Chi-2 (`p = 0,2821`)**.

---

**Fichiers livrés par M3 (Projet 3) :**
- `Projet3_RStudio/scripts/P3_02_afc_ANTOINE.R`
- `Projet3_RStudio/scripts/res_afc.rds`
- `Projet3_RStudio/captures/P3_02_afc_ANTOINE_output.txt`
- `Projet3_RStudio/captures/P3_B1_tableau_contingence.png`
- `Projet3_RStudio/captures/P3_B2_profils.png`
- `Projet3_RStudio/captures/P3_B3_inertie.png`
- `Projet3_RStudio/captures/P3_B4_biplot.png`
- `Projet3_RStudio/captures/P3_B5_cos2_contrib.png`
- `Projet3_RStudio/rapport/P3_LOT_M3_ANTOINE.md`
- `Projet3_RStudio/presentation/P3_support_presentation_ANTOINE.md`
