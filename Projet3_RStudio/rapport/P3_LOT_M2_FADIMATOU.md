# Projet 3 – Partie A : ACP normée, A3 à A7 · Lot M2 (FADIMATOU SAIDOU)

**Relecteur : M4 – ABBO** · Script : `P3_01_acp_FADIMATOU.R` · Données : `donnees_prep.rds` (M1)
Preuves : `captures/P3_01_acp_FADIMATOU_output.txt` et graphiques `captures/P3_A4_…` à `P3_A6_…`
Transmis à M4 : `scripts/res_acp.rds` (objet `res_acp` et `nb_axes` = 3)

**A3. ACP normée et centrage-réduction.** L'ACP est réalisée avec `PCA(X, scale.unit = TRUE)`.
- **Pourquoi réduire ?** Les variables ont des unités différentes (années, mois, heures, Go, FCFA, nombres) et des dispersions très différentes : l'écart-type va de **0,96** pour les réclamations à **4 790** pour les dépenses.
- **Sans réduction**, les dépenses écraseraient toutes les autres variables, uniquement à cause de leur unité.
- **Avec la réduction**, chaque variable a une variance de 1 et le même poids. L'ACP analyse alors la **matrice des corrélations**.

**A4. Valeurs propres**

| Axe | Valeur propre | % variance | % cumulé |
|---|---|---|---|
| 1 | 2,006 | 28,7 | 28,7 |
| 2 | 1,658 | 23,7 | 52,3 |
| 3 | 1,023 | 14,6 | **67,0** |
| 4 | 0,916 | 13,1 | 80,1 |
| 5 | 0,797 | 11,4 | 91,4 |
| 6 | 0,454 | 6,5 | 97,9 |
| 7 | 0,146 | 2,1 | 100 |

**On retient 3 axes** (67 % de l'inertie) :
- **Critère de Kaiser** : on garde les axes dont la valeur propre dépasse 1, c'est-à-dire ceux qui résument plus d'information qu'une variable initiale seule.
- **Éboulis** : après l'axe 3, la décroissance devient régulière.
- **Réserve** : l'axe 3 est juste au-dessus du seuil (1,02 contre 0,92 pour l'axe 4). Il est donc fragile.
- **Visualisation** : on utilise le plan 1-2, qui représente 52 % de l'inertie.

Figures : `P3_A4_valeurs_propres.png`, `P3_A4_eboulis.png`.

**A5. Cercle des corrélations, contributions et cos²** (seuil de contribution moyen : 100/7 = 14,3 %)

| Variable | r axe 1 | r axe 2 | r axe 3 | Ctr 1 | Ctr 2 | Ctr 3 | cos² (3 axes) |
|---|---|---|---|---|---|---|---|
| Heures_connexion | **0,86** | −0,40 | 0,04 | **37,2** | 9,5 | 0,2 | 0,91 |
| Volume_donnees | **0,85** | −0,41 | 0,14 | **36,3** | 10,1 | 1,8 | 0,92 |
| Depenses | **0,58** | **0,55** | −0,19 | **16,9** | **18,4** | 3,6 | 0,68 |
| Age | 0,29 | **0,72** | −0,35 | 4,2 | **31,1** | 11,6 | 0,72 |
| Anciennete | 0,07 | 0,50 | 0,15 | 0,3 | **14,8** | 2,1 | 0,27 |
| Nb_reclamations | 0,31 | 0,46 | 0,36 | 4,7 | 12,9 | 12,5 | 0,44 |
| Nb_services | −0,07 | 0,23 | **0,84** | 0,3 | 3,1 | **68,2** | 0,76 |

- **Axe 1 : intensité d'usage numérique.**
  - Les heures de connexion et le volume de données sont presque superposés sur le cercle : ils sont très corrélés entre eux.
  - Les dépenses vont dans le même sens.
  - À droite se trouvent les gros consommateurs, à gauche les petits.
- **Axe 2 : âge, ancienneté et dépenses.**
  - Il est porté par l'âge, puis les dépenses et l'ancienneté.
  - Les variables d'usage y sont légèrement négatives : à usage égal, les clients plus âgés et plus anciens consomment un peu moins de données mais dépensent davantage.
- **Axe 3 : nombre de services souscrits.** C'est presque une seule variable, avec 68 % de contribution.
- **cos².** L'usage, le nombre de services, l'âge et les dépenses sont bien représentés. Les réclamations (0,44) et surtout l'ancienneté (0,27) le sont mal : leur interprétation sur ces axes doit rester prudente.

Figures : `P3_A5_cercle_axes12.png`, `P3_A5_cercle_axes13.png`.

**A6. Projection des individus**
- **Axe 1 : petits contre gros consommateurs.**
  - Les 10 clients les plus à droite (par exemple CL018, CL031, CL078) font en moyenne **5,8 h/jour et 58,8 Go/mois pour 19 150 FCFA**.
  - Les 10 plus à gauche (par exemple CL033, CL073, CL105) font **0,6 h/jour et 4,7 Go pour 9 810 FCFA**.
  - La moyenne générale est de 3,3 h, 28,3 Go et 14 145 FCFA.
- **Axe 2 : clients plus âgés, anciens et dépensiers en haut** (CL086, CL011, CL039), **clients jeunes et récents en bas** (CL042, CL024, CL060).
- **Forme du nuage.** C'est un **continuum** sans groupes nettement séparés.
- **Qualité de représentation.** Seuls 46 clients sur 120 sont bien représentés sur le plan 1-2 (cos² ≥ 0,6) et 32 y sont mal représentés (cos² < 0,3). Leur position ne doit pas être sur-interprétée.
- **Type d'abonnement (variable illustrative).** Les ellipses Prépayé et Postpayé se recouvrent largement.

Figures : `P3_A6_individus.png`, `P3_A6_biplot.png`, `P3_A6_individus_abonnement.png`.

**A7. Deux conclusions opérationnelles et leurs limites**
1. **Segmenter les offres data selon l'intensité d'usage (axe 1).** Le temps de connexion et le volume vont de pair et constituent la première source de différence entre clients. CamerDigital peut proposer des forfaits « gros volume » aux clients à droite de l'axe 1, et des offres légères ou d'initiation à ceux de gauche.
2. **Valoriser les clients âgés et anciens (axe 2) par des offres de fidélité ou de services plutôt que de volume.** Ils dépensent plus sans consommer plus de données.

**Limites :**
- 52 % de l'inertie seulement est visible sur le plan 1-2.
- Beaucoup de clients sont mal représentés.
- L'échantillon est petit (120 clients) et **synthétique**.
- L'ACP décrit des **corrélations**, pas des causes.
- Les valeurs manquantes sont imputées.

