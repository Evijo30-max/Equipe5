-- =====================================================================
-- PROJET 1 - Script 02 - Roles, comptes et privileges (sujet §4.1 a 4.4)
-- Responsable : M2 - FADIMATOU SAIDOU     Relecteur : M3 - ANTOINE
-- A executer dans le Query Tool de entreprise_tp, connecte en "postgres"
-- (compte administrateur). Les tests (§4.5) et le REVOKE (§4.7) sont
-- dans le script P1_02b_tests_privileges_FADIMATOU.sql.
-- =====================================================================
SET client_encoding = 'UTF8';

-- ---------------------------------------------------------------------
-- 0. Nettoyage (permet de relancer le script sans erreur).
--    Les roles existent au niveau du SERVEUR (pas d'une seule base) :
--    on retire d'abord leurs droits dans cette base, puis on les supprime.
-- ---------------------------------------------------------------------
DO $$
DECLARE r TEXT;
BEGIN
  FOREACH r IN ARRAY ARRAY['user_commercial','user_stock','user_comptable',
                           'user_logistique','user_superviseur',
                           'role_commercial','role_stock','role_comptabilite',
                           'role_logistique','role_supervision']
  LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('DROP OWNED BY %I', r);
      EXECUTE format('DROP ROLE %I', r);
    END IF;
  END LOOP;
END $$;

-- ---------------------------------------------------------------------
-- §4.1 Les 5 roles "metier" (groupes de privileges, sans connexion)
-- ---------------------------------------------------------------------
CREATE ROLE role_commercial   NOLOGIN;
CREATE ROLE role_stock        NOLOGIN;
CREATE ROLE role_comptabilite NOLOGIN;
CREATE ROLE role_logistique   NOLOGIN;
CREATE ROLE role_supervision  NOLOGIN;

-- ---------------------------------------------------------------------
-- §4.2 Les 5 comptes de connexion (LOGIN), SANS SUPERUSER
--      Remplacer chaque <MOT_DE_PASSE_...> avant une vraie utilisation :
--      aucun vrai mot de passe n'est depose sur GitHub.
-- §4.3 Chaque compte est associe a son role (IN ROLE)
-- ---------------------------------------------------------------------
CREATE ROLE user_commercial  LOGIN PASSWORD '<MOT_DE_PASSE_COMMERCIAL>' NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_commercial;
CREATE ROLE user_stock       LOGIN PASSWORD '<MOT_DE_PASSE_STOCK>'      NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_stock;
CREATE ROLE user_comptable   LOGIN PASSWORD '<MOT_DE_PASSE_COMPTABLE>'  NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_comptabilite;
CREATE ROLE user_logistique  LOGIN PASSWORD '<MOT_DE_PASSE_LOGISTIQUE>' NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_logistique;
CREATE ROLE user_superviseur LOGIN PASSWORD '<MOT_DE_PASSE_SUPERVISEUR>' NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_supervision;

-- ---------------------------------------------------------------------
-- §4.4 Privileges selon le principe du MOINDRE PRIVILEGE
-- ---------------------------------------------------------------------
-- Par defaut, tout le monde (PUBLIC) peut se connecter a une base :
-- on retire ce droit et on le donne seulement a nos 5 roles.
REVOKE CONNECT ON DATABASE entreprise_tp FROM PUBLIC;
GRANT  CONNECT ON DATABASE entreprise_tp
       TO role_commercial, role_stock, role_comptabilite, role_logistique, role_supervision;
GRANT  USAGE ON SCHEMA public
       TO role_commercial, role_stock, role_comptabilite, role_logistique, role_supervision;

-- COMMERCIAL : gere les clients et saisit les commandes.
GRANT SELECT, INSERT, UPDATE ON clients, commandes, lignes_commande TO role_commercial;
GRANT SELECT ON produits TO role_commercial;               -- consulter prix/stock, sans les modifier
-- Les colonnes SERIAL utilisent des sequences : sans ce droit, INSERT echoue.
GRANT USAGE ON SEQUENCE clients_id_client_seq, commandes_id_commande_seq,
                        lignes_commande_id_ligne_seq TO role_commercial;

-- STOCK : gere le catalogue et les quantites en stock.
GRANT SELECT, INSERT, UPDATE ON produits TO role_stock;
GRANT SELECT ON lignes_commande, commandes TO role_stock;   -- voir ce qui sort du stock
GRANT USAGE ON SEQUENCE produits_id_produit_seq TO role_stock;

-- COMPTABILITE : enregistre et confirme les paiements.
GRANT SELECT, INSERT, UPDATE ON paiements TO role_comptabilite;
GRANT SELECT ON commandes, clients, lignes_commande TO role_comptabilite;
GRANT USAGE ON SEQUENCE paiements_id_paiement_seq TO role_comptabilite;

-- LOGISTIQUE : consulte les commandes a livrer et ne modifie QUE le statut.
GRANT SELECT ON commandes, lignes_commande, clients, produits TO role_logistique;
GRANT UPDATE (statut) ON commandes TO role_logistique;     -- privilege au niveau colonne

-- SUPERVISION : lecture seule sur toutes les tables.
GRANT SELECT ON ALL TABLES IN SCHEMA public TO role_supervision;

-- Aucun role ne recoit DELETE : les suppressions restent reservees au DBA.

-- ---------------------------------------------------------------------
-- Verification : tableau des privileges accordes (capture pour le rapport)
-- ---------------------------------------------------------------------
SELECT grantee AS role, table_name AS table_,
       string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.role_table_grants
WHERE grantee LIKE 'role_%'
GROUP BY grantee, table_name
ORDER BY grantee, table_name;

-- Les comptes, leur role et l'absence de SUPERUSER
SELECT u.rolname AS compte, u.rolcanlogin AS peut_se_connecter,
       u.rolsuper AS superuser, r.rolname AS role_associe
FROM pg_roles u
JOIN pg_auth_members m ON m.member = u.oid
JOIN pg_roles r ON r.oid = m.roleid
WHERE u.rolname LIKE 'user_%'
ORDER BY u.rolname;
