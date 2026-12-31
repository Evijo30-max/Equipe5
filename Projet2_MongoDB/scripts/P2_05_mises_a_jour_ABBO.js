// =====================================================================
// PROJET 2 - Script 05 - Informations complementaires (S4) et mises a jour (C6 / S6)
// Responsable : M4 - ABBO             Relecteur : M3 - ANTOINE
// =====================================================================

db = db.getSiblingDB("universite");

// ---------------------------------------------------------------------
// S4 - Ajouter des informations complementaires a CERTAINS etudiants
//      seulement, sans imposer les memes champs a tous (schema flexible)
// ---------------------------------------------------------------------
// Marie Ngono : pieces justificatives
db.etudiants.updateOne(
  { matricule: "ITT3-IR-001" },
  { $set: { pieces_justificatives: [
      { type: "Acte de naissance",   fichier: "acte_ngono.pdf",   date_depot: new Date("2025-09-20") },
      { type: "Releve de notes BTS", fichier: "releve_ngono.pdf", date_depot: new Date("2025-09-22") }
  ] } }
);
// Ibrahim Hamadou : certifications
db.etudiants.updateOne(
  { matricule: "ITT3-GL-003" },
  { $set: { certifications: [
      { intitule: "Oracle Certified Associate Java", organisme: "Oracle", annee: 2025 },
      { intitule: "MongoDB Associate Developer",     organisme: "MongoDB", annee: 2026 }
  ] } }
);
// Laure Tchoumi : stage
db.etudiants.updateOne(
  { matricule: "ITT3-TEL-004" },
  { $set: { stages: [
      { entreprise: "Camtel", poste: "Stagiaire reseaux", ville: "Yaounde",
        debut: new Date("2025-07-01"), fin: new Date("2025-08-31") }
  ] } }
);

// Preuve : seuls certains documents possedent ces champs ($exists)
print("Avec pieces_justificatives : " + db.etudiants.countDocuments({ pieces_justificatives: { $exists: true } }));
print("Avec certifications        : " + db.etudiants.countDocuments({ certifications: { $exists: true } }));
print("Avec stages                : " + db.etudiants.countDocuments({ stages: { $exists: true } }));
print("Sans aucun champ complementaire : " + db.etudiants.countDocuments({
  pieces_justificatives: { $exists: false }, certifications: { $exists: false }, stages: { $exists: false } }));
printjson(db.etudiants.findOne({ matricule: "ITT3-GL-003" }, { _id: 0, matricule: 1, identite: 1, certifications: 1 }));

// ---------------------------------------------------------------------
// C6 / S6 - Mettre a jour les informations d'un etudiant (Paul Abena)
//   $set   : modifier / ajouter une valeur (ici le quartier et le niveau d'avancement)
//   $push  : ajouter un element a un tableau (nouvelle UE, nouvelle piece)
//   $unset : supprimer un champ (la remarque "dossier incomplet")
// ---------------------------------------------------------------------
print("== AVANT la mise a jour :");
printjson(db.etudiants.findOne({ matricule: "ITT3-IR-002" }, { _id: 0 }));

const res = db.etudiants.updateOne(
  { matricule: "ITT3-IR-002" },
  {
    $set:   { "coordonnees.adresse.quartier": "Bonapriso", "coordonnees.email": "p.abena@univ.cm" },
    $push:  { ue_inscrites: "ITT303",
              pieces_justificatives: { type: "Releve de notes", fichier: "releve_abena.pdf", date_depot: new Date("2025-11-15") } },
    $unset: { remarque: "" }
  }
);
printjson(res);   // matchedCount: 1, modifiedCount: 1

print("== APRES la mise a jour :");
printjson(db.etudiants.findOne({ matricule: "ITT3-IR-002" }, { _id: 0 }));
