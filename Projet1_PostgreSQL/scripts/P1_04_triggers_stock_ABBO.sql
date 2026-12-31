-- =====================================================================
-- PROJET 1 - Script 04 - Declencheurs de gestion automatique des stocks
-- Groupe 2 : taches T1, T2, T3, T4
-- Responsable : M4 - ABBO             Relecteur : M5 - ERIC
-- A executer APRES le script 01 (donnees initiales deja inserees),
-- sinon les stocks de depart seraient faux.
-- =====================================================================
SET client_encoding = 'UTF8';

-- ---------------------------------------------------------------------
-- Fonction PL/pgSQL appelee par le declencheur.
-- Variables speciales :
--   TG_OP : l'operation qui a declenche ('INSERT', 'UPDATE' ou 'DELETE')
--   NEW   : la ligne APRES l'operation (INSERT, UPDATE)
--   OLD   : la ligne AVANT l'operation (UPDATE, DELETE)
-- Logique :
--   INSERT : stock = stock - NEW.quantite                       (T1)
--   UPDATE : stock = stock - (NEW.quantite - OLD.quantite)      (T2)
--            (si le produit change : on rend a l'ancien, on retire au nouveau)
--   DELETE : stock = stock + OLD.quantite                       (T3)
--   Avant chaque retrait : si le stock deviendrait negatif -> erreur (T4)
-- SECURITY DEFINER : la fonction s'execute avec les droits de son
-- proprietaire (postgres). Ainsi un commercial peut saisir une ligne de
-- commande sans avoir lui-meme le droit de modifier la table produits.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_maj_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_stock   INTEGER;
    v_libelle VARCHAR(100);
BEGIN
    -- 1) Restituer l'ancienne quantite (UPDATE et DELETE)
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        UPDATE produits
        SET stock = stock + OLD.quantite
        WHERE id_produit = OLD.id_produit;
    END IF;

    -- 2) Retirer la nouvelle quantite (INSERT et UPDATE), avec controle
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        -- FOR UPDATE verrouille la ligne du produit pendant la verification
        SELECT stock, libelle INTO v_stock, v_libelle
        FROM produits
        WHERE id_produit = NEW.id_produit
        FOR UPDATE;

        IF v_stock < NEW.quantite THEN                                  -- T4
            RAISE EXCEPTION
              'Stock insuffisant pour le produit "%" (id %) : stock disponible = %, quantite demandee = %',
              v_libelle, NEW.id_produit, v_stock, NEW.quantite
              USING ERRCODE = 'check_violation';
        END IF;

        UPDATE produits
        SET stock = stock - NEW.quantite
        WHERE id_produit = NEW.id_produit;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

-- Le declencheur : apres chaque INSERT, UPDATE de quantite/produit, DELETE
DROP TRIGGER IF EXISTS trg_maj_stock ON lignes_commande;
CREATE TRIGGER trg_maj_stock
AFTER INSERT OR UPDATE OF quantite, id_produit OR DELETE
ON lignes_commande
FOR EACH ROW
EXECUTE FUNCTION fn_maj_stock();

-- Verification : le declencheur existe
SELECT tgname AS declencheur, tgrelid::regclass AS table_,
       pg_get_triggerdef(oid) AS definition
FROM pg_trigger
WHERE tgname = 'trg_maj_stock';

-- Stocks de depart (avant tout test) : 10 / 15 / 30 / 40 / 12
SELECT id_produit, libelle, stock FROM produits ORDER BY id_produit;
