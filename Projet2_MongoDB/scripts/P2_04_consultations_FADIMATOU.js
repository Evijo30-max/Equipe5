// =====================================================================
// PROJET 2 - Script 04 - Consultations (C5), filiere (S5), agregation (bonus)
// Responsable : M2 - FADIMATOU SAIDOU     Relecteur : M5 - ERIC
// Prerequis   : P2_01 (ANTOINE), P2_02 et P2_03 (ERIC)
// Execution   : Compass > shell mongosh > coller une requete > Entree
//          ou : mongosh --quiet --file P2_04_consultations_FADIMATOU.js
// Ce script lit seulement : il ne modifie aucune donnee.
// =====================================================================

db = db.getSiblingDB("universite_tp");

// Le dossier de test insere par ERIC est exclu des resultats ($ne = different de)
var MATRICULE_TEST = "ETU-2026-9999";

// ---------------------------------------------------------------------
// C5 - Consultation n°1 : FILTRE + PROJECTION + TRI
// Etudiants de niveau L3, tries par nom (ordre alphabetique).
//   filtre     : { "formation.niveau": "L3" }
//   projection : 1 = afficher, _id: 0 = masquer
//   tri        : 1 = croissant, -1 = decroissant
// ---------------------------------------------------------------------
print("== C5-1 : etudiants de niveau L3, tries par nom");
printjson(
  db.etudiants.find(
    { "formation.niveau": "L3" },
    { _id: 0, matricule: 1, "identite.nom": 1, "identite.prenoms": 1, "formation.filiere": 1 }
  ).sort({ "identite.nom": 1 }).toArray()
);

// ---------------------------------------------------------------------
// C5 - Consultation n°2 : filtre sur un champ imbrique ET un tableau
// Etudiants habitant Douala ET inscrits a l'UE "BDD NoSQL",
// du plus jeune au plus age (date de naissance decroissante).
//   "formation.ue": "BDD NoSQL" -> vrai si le tableau CONTIENT cette valeur
//   Les dates sont des textes AAAA-MM-JJ : l'ordre alphabetique est
//   donc aussi l'ordre chronologique.
// ---------------------------------------------------------------------
print("== C5-2 : etudiants de Douala inscrits en BDD NoSQL, du plus jeune au plus age");
printjson(
  db.etudiants.find(
    { "coordonnees.adresse.ville": "Douala", "formation.ue": "BDD NoSQL" },
    { _id: 0, matricule: 1, "identite.nom": 1, "identite.date_naissance": 1, "coordonnees.adresse.quartier": 1 }
  ).sort({ "identite.date_naissance": -1 }).toArray()
);

// ---------------------------------------------------------------------
// S5 - Rechercher les etudiants d'une filiere donnee
// La filiere est dans le sous-document "formation" : on utilise la
// NOTATION POINTEE "formation.filiere" (entre guillemets).
// ---------------------------------------------------------------------
var filtreFiliere = { "formation.filiere": "Informatique", matricule: { $ne: MATRICULE_TEST } };
print("== S5 : etudiants de la filiere Informatique (hors dossier de test)");
printjson(
  db.etudiants.find(
    filtreFiliere,
    { _id: 0, matricule: 1, "identite.nom": 1, "identite.prenoms": 1, "formation.niveau": 1 }
  ).sort({ matricule: 1 }).toArray()
);
print("Nombre : " + db.etudiants.countDocuments(filtreFiliere));

// ---------------------------------------------------------------------
// BONUS - Agregation : nombre d'etudiants par filiere
//   $match : ignore le dossier de test
//   $group : regroupe par filiere et compte ($sum: 1)
//   $sort  : du plus grand effectif au plus petit, puis par nom
// ---------------------------------------------------------------------
print("== BONUS : nombre d'etudiants par filiere");
printjson(
  db.etudiants.aggregate([
    { $match: { matricule: { $ne: MATRICULE_TEST } } },
    { $group: { _id: "$formation.filiere", nb_etudiants: { $sum: 1 } } },
    { $sort: { nb_etudiants: -1, _id: 1 } }
  ]).toArray()
);
