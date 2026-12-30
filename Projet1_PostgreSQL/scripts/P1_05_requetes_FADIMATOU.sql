-- =====================================================================
-- PROJET 1 - Script 05 - Requetes du Groupe 2 : T6 (jointures), T7 (sous-requete)
-- Responsable : M2 - FADIMATOU SAIDOU     Relecteur : M3 - ANTOINE
-- A executer dans le Query Tool de entreprise_tp.
-- =====================================================================
SET client_encoding = 'UTF8';

-- ---------------------------------------------------------------------
-- G2-T6 : requete avec JOINTURES affichant les produits et les quantites
--          commandees
-- ---------------------------------------------------------------------
-- (a) Detail : chaque ligne de commande avec son produit, sa commande et
--     son client (jointure de 4 tables)
SELECT c.id_commande,
       cl.nom            AS client,
       c.statut,
       p.libelle         AS produit,
       l.quantite        AS quantite_commandee,
       l.prix_unitaire,
       l.quantite * l.prix_unitaire AS sous_total
FROM lignes_commande l
JOIN produits  p  ON p.id_produit  = l.id_produit
JOIN commandes c  ON c.id_commande = l.id_commande
JOIN clients   cl ON cl.id_client  = c.id_client
ORDER BY c.id_commande, p.libelle;

-- (b) Synthese par produit : quantite totale commandee et stock actuel.
--     LEFT JOIN : on garde aussi les produits jamais commandes (Routeur).
--     Les commandes ANNULEES ne sont pas comptees.
SELECT p.id_produit,
       p.libelle,
       COALESCE(SUM(l.quantite), 0)      AS quantite_totale_commandee,
       COUNT(DISTINCT l.id_commande)     AS nb_commandes,
       p.stock                           AS stock_actuel
FROM produits p
LEFT JOIN (lignes_commande l
           JOIN commandes c ON c.id_commande = l.id_commande
                           AND c.statut <> 'ANNULEE')
       ON l.id_produit = p.id_produit
GROUP BY p.id_produit, p.libelle, p.stock
ORDER BY quantite_totale_commandee DESC;

-- ---------------------------------------------------------------------
-- G2-T7 : SOUS-REQUETE - produits dont le stock est inferieur au stock moyen
-- ---------------------------------------------------------------------
-- La sous-requete (SELECT AVG(stock) FROM produits) est calculee une fois,
-- puis chaque produit est compare a cette moyenne.
SELECT id_produit,
       libelle,
       stock,
       (SELECT ROUND(AVG(stock), 2) FROM produits) AS stock_moyen
FROM produits
WHERE stock < (SELECT AVG(stock) FROM produits)
ORDER BY stock;
