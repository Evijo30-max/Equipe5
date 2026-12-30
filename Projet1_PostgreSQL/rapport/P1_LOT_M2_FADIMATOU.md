# Projet 1 – PostgreSQL · Lot M2 (FADIMATOU SAIDOU)

**Relecteur : M3 – ANTOINE** · Base `entreprise_tp`
Scripts : `P1_02_privileges_FADIMATOU.sql`, `P1_02b_tests_privileges_FADIMATOU.sql`, `P1_05_requetes_FADIMATOU.sql`
Preuves : fichiers `captures/P1_*_FADIMATOU_output.txt`

## II.4 – Rôles, comptes et privilèges

**§4.1 à 4.3.**
- Cinq rôles `NOLOGIN` (des groupes de droits) : `role_commercial`, `role_stock`, `role_comptabilite`, `role_logistique` et `role_supervision`.
- Cinq comptes `LOGIN`, chacun membre de son rôle (`IN ROLE`) : `user_commercial`, `user_stock`, `user_comptable`, `user_logistique` et `user_superviseur`.
- Aucun compte n'est `SUPERUSER` : la requête de vérification affiche `superuser = f`.

**§4.4 Privilèges (moindre privilège)**

| Rôle | Droits accordés | Justification |
|---|---|---|
| role_commercial | SELECT, INSERT, UPDATE sur clients, commandes, lignes_commande ; SELECT sur produits ; USAGE sur leurs séquences | Il saisit des clients et des commandes et consulte les prix, sans les modifier |
| role_stock | SELECT, INSERT, UPDATE sur produits ; SELECT sur commandes et lignes_commande | Il gère le catalogue et voit les sorties de stock |
| role_comptabilite | SELECT, INSERT, UPDATE sur paiements ; SELECT sur commandes, clients, lignes | Il enregistre et confirme les paiements |
| role_logistique | SELECT sur commandes, lignes, clients, produits ; **UPDATE(statut)** sur commandes uniquement | Il fait seulement passer une commande à « LIVREE » |
| role_supervision | SELECT sur toutes les tables | Lecture seule pour le contrôle |

Choix complémentaires :
- `REVOKE CONNECT ... FROM PUBLIC`, puis `CONNECT` accordé aux seuls 5 rôles.
- **Aucun rôle ne reçoit DELETE**.
- Les droits `USAGE` sur les séquences sont indispensables, sinon un `INSERT` dans une colonne `SERIAL` échoue.

**§4.5 Tests** (script 02b, avec `SET ROLE`)

| Test | Compte | Opération | Résultat |
|---|---|---|---|
| Autorisé 1 | user_stock | `UPDATE produits SET stock = stock + 5` | ✅ Routeur passe de 12 à 17, puis revient à 12 |
| Autorisé 2 | user_comptable | `INSERT INTO paiements` | ✅ Paiement ajouté |
| Interdit 1 | user_stock | `SELECT * FROM paiements` | ❌ `ERREUR : droit refusé pour la table paiements` |
| Interdit 2 | user_comptable | `DELETE FROM paiements` | ❌ `droit refusé pour la table paiements` |
| Interdit 3 | user_logistique | `UPDATE commandes SET montant_total = 0` | ❌ `droit refusé pour la table commandes` (seule la colonne statut est permise) |

**§4.6 Rôle PostgreSQL, compte de connexion et utilisateur fonctionnel**
- **Rôle PostgreSQL** (`role_stock`…) : un objet du **serveur** qui regroupe des privilèges. Créé en `NOLOGIN`, il ne sert pas à se connecter : on l'attribue à des comptes, ce qui évite de répéter les `GRANT`.
- **Compte de connexion** (`user_stock`…) : un rôle avec l'attribut `LOGIN` et un mot de passe. Il sert à s'**authentifier** auprès du serveur et hérite des droits du rôle dont il est membre.
- **Utilisateur fonctionnel** (table `utilisateurs` : Paul, Marie…) : une simple **donnée métier** stockée dans une table. PostgreSQL ne s'en sert pas pour contrôler les accès. Il sert à tracer qui a géré une commande (`commandes.id_utilisateur`). Marie (« Responsable stock ») peut se connecter avec le compte `user_stock`, mais ce lien relève de l'application, pas du SGBD.

**§4.7 REVOKE**
- `REVOKE UPDATE ON produits FROM role_stock;` : le même `UPDATE` qui fonctionnait au test 1 renvoie maintenant `droit refusé pour la table produits`.
- Le droit est ensuite rendu avec `GRANT`.

## IV – Requêtes du Groupe 2 (G2-T6 et G2-T7)
**G2-T6 (jointures).** La requête (a) joint 4 tables : `lignes_commande`, `produits`, `commandes` et `clients`. Elle affiche chaque produit commandé avec la quantité, le client et le sous-total. La requête (b) fait une synthèse par produit avec `LEFT JOIN`, pour garder aussi le Routeur, jamais commandé. Les commandes annulées sont exclues.

| Produit | Qté commandée | Nb commandes | Stock |
|---|---|---|---|
| Souris | 4 | 3 | 40 |
| Clavier | 3 | 2 | 30 |
| Imprimante | 2 | 2 | 15 |
| Ordinateur | 2 | 2 | 10 |
| Routeur | 0 | 0 | 12 |

**G2-T7 (sous-requête).** Le stock moyen vaut **21,4**. Les produits en dessous sont l'**Ordinateur (10)**, le **Routeur (12)** et l'**Imprimante (15)**. La sous-requête `(SELECT AVG(stock) FROM produits)` est calculée une fois, puis chaque produit lui est comparé.

