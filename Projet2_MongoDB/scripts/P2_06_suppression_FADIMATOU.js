// =====================================================================
// PROJET 2 - Script 06 - Suppression CONTROLEE du dossier de test (C7 / S7)
// Responsable : M2 - FADIMATOU SAIDOU     Relecteur : M5 - ERIC
// Prerequis   : P2_03_insertions_ERIC.js (il cree le dossier ETU-2026-9999)
// Regle : JAMAIS deleteMany({}), qui viderait toute la collection.
// Pour rejouer ce script, relancer d'abord P2_03_insertions_ERIC.js.
// =====================================================================

db = db.getSiblingDB("universite_tp");

// Double securite : le matricule (unique) ET le nom du dossier de test
var filtreTest = { matricule: "ETU-2026-9999", "identite.nom": "DOSSIER_TEST_SUPPRESSION" };

// 1) AVANT : afficher le dossier qui va etre supprime et compter
print("== AVANT : dossier cible");
printjson(db.etudiants.findOne(filtreTest));
print("Nombre total de dossiers          : " + db.etudiants.countDocuments({}));
print("Dossiers correspondant au filtre  : " + db.etudiants.countDocuments(filtreTest));  // doit valoir 1

// 2) SUPPRESSION : deleteOne supprime au plus UN document
print("== SUPPRESSION");
printjson(db.etudiants.deleteOne(filtreTest));      // deletedCount: 1

// 3) APRES : prouver que le dossier n'existe plus et que les autres sont intacts
print("== APRES");
print("findOne du dossier de test        : " + db.etudiants.findOne(filtreTest));          // null
print("Dossiers correspondant au filtre  : " + db.etudiants.countDocuments(filtreTest));   // 0
print("Nombre total de dossiers          : " + db.etudiants.countDocuments({}));           // un de moins
