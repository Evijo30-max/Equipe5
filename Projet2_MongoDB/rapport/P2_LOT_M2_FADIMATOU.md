# Projet 2 – MongoDB · Lot M2 (FADIMATOU SAIDOU)

**Relecteur : M5 – ERIC** · Base `universite_tp`, collection `etudiants`
Scripts : `P2_04_consultations_FADIMATOU.js`, `P2_06_suppression_FADIMATOU.js`
Preuves : `captures/P2_04_consultations_FADIMATOU_output.txt`, `captures/P2_06_suppression_FADIMATOU_output.txt`

Les requêtes portent sur les 5 dossiers importés par M5 et sur son dossier de test `ETU-2026-9999`.

## C5 – Consultations avec filtre, projection et tri

**C5-1 – Étudiants de niveau L3, triés par nom.**
```js
db.etudiants.find(
  { "formation.niveau": "L3" },
  { _id: 0, matricule: 1, "identite.nom": 1, "identite.prenoms": 1, "formation.filiere": 1 }
).sort({ "identite.nom": 1 })
```
- Le **filtre** garde les étudiants de niveau L3.
- La **projection** n'affiche que les champs utiles (1 = afficher, `_id: 0` = masquer).
- Le **tri** classe par nom croissant.
- **Résultat** : 2 étudiants, MBARGA puis NGUEMA.

**C5-2 – Étudiants de Douala inscrits en « BDD NoSQL », du plus jeune au plus âgé.**
```js
db.etudiants.find(
  { "coordonnees.adresse.ville": "Douala", "formation.ue": "BDD NoSQL" },
  { _id: 0, matricule: 1, "identite.nom": 1, "identite.date_naissance": 1, "coordonnees.adresse.quartier": 1 }
).sort({ "identite.date_naissance": -1 })
```
- `"coordonnees.adresse.ville"` atteint un champ imbriqué sur 2 niveaux.
- `"formation.ue": "BDD NoSQL"` est vrai si le **tableau contient** cette valeur.
- Les dates sont des textes au format AAAA-MM-JJ : leur ordre alphabétique est aussi l'ordre chronologique.
- **Résultat** : MBARGA (2003), puis ETOGA (2001).

## S5 – Étudiants d'une filière donnée
```js
db.etudiants.find(
  { "formation.filiere": "Informatique", matricule: { $ne: "ETU-2026-9999" } },
  { _id: 0, matricule: 1, "identite.nom": 1, "identite.prenoms": 1, "formation.niveau": 1 }
).sort({ matricule: 1 })
```
- La **notation pointée** `"formation.filiere"`, entre guillemets, interroge un champ du sous-document `formation`.
- `$ne` (différent de) écarte le dossier de test, lui aussi inscrit en Informatique.
- **Résultat** : 3 étudiants, MBARGA (L3), ETOGA (M1) et NGUEMA (L3).

## Bonus – Nombre d'étudiants par filière
Le pipeline enchaîne `$match` (écarter le dossier de test), `$group` (regrouper par filière et compter avec `$sum: 1`) et `$sort`.

| Filière | Nombre d'étudiants |
|---|---:|
| Informatique | 3 |
| Economie | 1 |
| Genie civil | 1 |

## C7 / S7 – Suppression contrôlée du dossier de test
Filtre utilisé : `{ matricule: "ETU-2026-9999", "identite.nom": "DOSSIER_TEST_SUPPRESSION" }`

1. **Avant** : `findOne` affiche le dossier. La collection contient 6 documents, et le filtre en sélectionne exactement **1**.
2. **Suppression** : `deleteOne` renvoie `{ acknowledged: true, deletedCount: 1 }`.
3. **Après** : `findOne` renvoie `null`, `countDocuments` avec le filtre renvoie **0**, et il reste 5 documents.

**Sécurité :**
- Le filtre porte sur le **matricule**, qui est unique, et sur le **nom du dossier de test**.
- `deleteOne` supprime au plus un document.
- `deleteMany({})` n'est jamais utilisé : il viderait toute la collection.
