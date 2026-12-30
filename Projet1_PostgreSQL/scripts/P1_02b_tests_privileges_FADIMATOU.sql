-- =====================================================================
-- PROJET 1 - Script 02b - Tests des privileges (§4.5) et REVOKE (§4.7)
-- Responsable : M2 - FADIMATOU SAIDOU     Relecteur : M3 - ANTOINE
-- ---------------------------------------------------------------------
-- IMPORTANT (pgAdmin) : executer ce script BLOC PAR BLOC.
--   Selectionner a la souris les lignes d'UN bloc, puis F5 :
--   seule la selection est executee. Faire une capture apres chaque bloc.
-- SET ROLE : l'administrateur agit "comme si" il etait le compte indique.
-- RESET ROLE : retour a l'administrateur (postgres).
-- Remarque : quand un bloc provoque une erreur, PostgreSQL annule tout
-- le bloc (y compris le SET ROLE) : on revient donc automatiquement a
-- l'administrateur. C'est pour cela que chaque test d'erreur est seul.
-- =====================================================================

-- ===== BLOC 1 : operation AUTORISEE n°1 - user_stock modifie un stock
SET ROLE user_stock;
SELECT current_user AS je_suis;
UPDATE produits SET stock = stock + 5 WHERE id_produit = 5;
SELECT id_produit, libelle, stock FROM produits WHERE id_produit = 5;  -- Routeur : 17
UPDATE produits SET stock = stock - 5 WHERE id_produit = 5;            -- remise a 12
RESET ROLE;

-- ===== BLOC 2 : operation AUTORISEE n°2 - user_comptable enregistre un paiement
SET ROLE user_comptable;
SELECT current_user AS je_suis;
INSERT INTO paiements (id_commande, montant, statut) VALUES (3, 10000, 'EN_ATTENTE');
SELECT id_paiement, id_commande, montant, statut FROM paiements WHERE id_commande = 3;
RESET ROLE;

-- ===== BLOC 3 : operation INTERDITE n°1 - user_stock lit les paiements
-- Resultat attendu : ERREUR "droit refuse pour la table paiements"
SET ROLE user_stock;
SELECT * FROM paiements;

-- ===== BLOC 4 : operation INTERDITE n°2 - user_comptable supprime un paiement
-- Resultat attendu : ERREUR "droit refuse pour la table paiements" (aucun DELETE accorde)
SET ROLE user_comptable;
DELETE FROM paiements WHERE id_commande = 3 AND montant = 10000;

-- ===== BLOC 5 : privilege au niveau COLONNE - la logistique ne change que le statut
SET ROLE user_logistique;
UPDATE commandes SET statut = 'LIVREE' WHERE id_commande = 2;          -- autorise
SELECT id_commande, statut FROM commandes WHERE id_commande = 2;
RESET ROLE;

-- ===== BLOC 6 : (suite) la logistique tente de modifier un montant -> ERREUR attendue
SET ROLE user_logistique;
UPDATE commandes SET montant_total = 0 WHERE id_commande = 2;

-- ===== BLOC 7 : §4.7 l'administrateur RETIRE un privilege avec REVOKE
RESET ROLE;
REVOKE UPDATE ON produits FROM role_stock;

-- ===== BLOC 8 : preuve de l'effet du REVOKE -> ERREUR attendue
--               (le meme UPDATE fonctionnait au BLOC 1)
SET ROLE user_stock;
UPDATE produits SET stock = stock + 1 WHERE id_produit = 1;

-- ===== BLOC 9 : remise en etat (en administrateur)
RESET ROLE;
GRANT UPDATE ON produits TO role_stock;                 -- on redonne le droit
UPDATE commandes SET statut = 'VALIDEE' WHERE id_commande = 2;
DELETE FROM paiements WHERE id_commande = 3 AND montant = 10000;
SELECT current_user AS je_suis;                         -- postgres
