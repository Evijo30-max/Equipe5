# Projet 1 — Texte du lot M3 (à insérer dans le rapport final)

> **Destination :** remplacer les balises `> [LOT M3]` des sections **III.5** et
> **IV — G2-T8, T9** dans `RAPPORT_FINAL_P1_G2_MODELE.md`.
> **Responsable :** M3 — NGUEGNI ONGOLO ANTOINE · **Relecteur :** M2 — FADIMATOU SAIDOU
> Livré séparément afin de ne pas modifier le modèle assemblé par M1.

---

## III.5 — Recherche sémantique avec pgvector (§5.1 à §5.4 + 8 questions)

**Responsable : M3 — NGUEGNI ONGOLO ANTOINE** | **Relecteur : M2 — FADIMATOU SAIDOU**  
**Script :** `Projet1_PostgreSQL/scripts/P1_03_pgvector_ANTOINE.sql`  
**Capture :** `Projet1_PostgreSQL/captures/P1_03_pgvector_ANTOINE_output.txt`  
**Environnement d'exécution :** PostgreSQL 18.4 (cluster temporaire isolé, port 55435) + extension **pgvector 0.8.6** installée localement (`vector.dll`, `vector.control`). Le script est idempotent (`CREATE EXTENSION IF NOT EXISTS`, `ADD COLUMN IF NOT EXISTS`).

### 5.1 Vérification de disponibilité et activation de l'extension

La requête sur `pg_available_extensions` confirme que `vector` (version `0.8.6`) est disponible sur le serveur. L'activation dans la base `entreprise_tp` est réalisée par :

```sql
CREATE EXTENSION IF NOT EXISTS vector;
```

La vérification dans `pg_extension` retourne bien `extname = vector`, `extversion = 0.8.6`.

### 5.2 et 5.3 Ajout de la colonne `embedding VECTOR(3)` et initialisation des vecteurs

La colonne `embedding VECTOR(3)` est ajoutée à la table `produits` (vérifiée via `\d produits`), puis les 5 vecteurs de démonstration sont initialisés :

| `id_produit` | `libelle` | `prix` (FCFA) | `stock` | `embedding` |
|---:|---|---:|---:|---|
| 1 | Ordinateur | 350 000,00 | 10 | `[0.9, 0.1, 0.1]` |
| 2 | Imprimante | 85 000,00 | 15 | `[0.8, 0.2, 0.1]` |
| 3 | Clavier | 12 000,00 | 30 | `[0.1, 0.9, 0.1]` |
| 4 | Souris | 8 000,00 | 40 | `[0.1, 0.8, 0.2]` |
| 5 | Routeur | 45 000,00 | 12 | `[0.7, 0.2, 0.2]` |

### 5.4 Recherche par distance cosinus (`<=>`) et interprétation

Pour le vecteur requête `[0.85, 0.15, 0.10]`, les 3 produits les plus proches obtenus réellement sous PostgreSQL 18.4 + pgvector 0.8.6 sont :

| Rang | `id_produit` | `libelle` | `prix` (FCFA) | `stock` | `distance_cosinus` |
|---:|---:|---|---:|---:|---:|
| 1 | 1 | Ordinateur | 350 000,00 | 10 | **0,002037** |
| 2 | 2 | Imprimante | 85 000,00 | 15 | **0,002450** |
| 3 | 5 | Routeur | 45 000,00 | 12 | **0,016784** |

**Interprétation :** les vecteurs `[0.9, 0.1, 0.1]` (Ordinateur), `[0.8, 0.2, 0.1]` (Imprimante) et `[0.7, 0.2, 0.2]` (Routeur) ont tous une forte première composante et forment un angle très faible avec la requête `[0.85, 0.15, 0.10]` (distances cosinus proches de 0). À l'inverse, `Clavier` et `Souris` sont dominés par la deuxième composante et sont donc écartés du top 3.

**Contraste vérifié avec `LIKE` :**

- `WHERE LOWER(libelle) LIKE '%ordinateur%'` → **1 ligne** (`Ordinateur`).
- `WHERE LOWER(libelle) LIKE '%laptop%'` → **0 ligne** (aucune correspondance lexicale).

### Réponses aux 8 questions du §5

1. **Quel est le rôle de pgvector ?**  
   `pgvector` est une extension PostgreSQL qui ajoute le type de données `vector`, des opérateurs de distance/similarité (cosinus `<=>`, euclidienne L2 `<->`, Manhattan `<+>`, produit scalaire `<#>`) et des index approchés (`IVFFlat`, `HNSW`). Elle permet de stocker des embeddings produits par un modèle d'IA et d'exécuter une recherche sémantique directement en SQL.

2. **Quelle est la fonction de la colonne `embedding` ?**  
   Elle conserve la représentation vectorielle numérique (« signature sémantique ») de chaque produit. C'est sur cette colonne que s'applique l'opérateur de distance `<=>`. Dans le TP, sa dimension est fixée à 3 pour rester lisible ; en production, les embeddings comportent généralement 768 à 1 536 dimensions.

3. **Que représente le vecteur fourni dans la requête ?**  
   Le vecteur `[0.85, 0.15, 0.10]::vector` représente le **vecteur de requête** exprimant le besoin recherché (ici un profil proche de l'Ordinateur). En production, ce vecteur est généré automatiquement à partir du texte saisi par l'utilisateur via le même modèle d'embeddings que celui utilisé pour indexer le catalogue.

4. **Que signifie l'opérateur `<=>` ?**  
   C'est l'opérateur de **distance cosinus** de `pgvector` : `a <=> b = 1 - (a · b) / (‖a‖ × ‖b‖)`. Elle vaut `0` lorsque deux vecteurs ont exactement la même direction (similarité maximale), `1` lorsqu'ils sont orthogonaux et `2` lorsqu'ils sont opposés.

5. **Pourquoi les résultats sont-ils classés selon la distance ?**  
   `ORDER BY embedding <=> '...'` trie les produits de la plus petite distance (plus grande similarité directionnelle) vers la plus grande. Couplé à `LIMIT 3`, cela retourne les 3 produits les plus proches dans l'espace vectoriel.

6. **Quelle est la différence entre recherche par mots-clés (`LIKE`) et recherche vectorielle ?**  
   `LIKE` réalise une recherche **lexicale** fondée sur la présence exacte d'une chaîne de caractères (sensible aux synonymes et reformulations : `'%laptop%'` renvoie 0 ligne). La recherche vectorielle effectue une recherche **sémantique** par proximité dans un espace numérique : deux expressions de sens proche donnent des vecteurs voisins même sans mot commun.

7. **Pourquoi 3 dimensions ne suffisent-elles pas pour une vraie compréhension sémantique ?**  
   Trois axes sont trop pauvres pour coder les nuances fonctionnelles, techniques et contextuelles d'un catalogue réel. Des produits très différents peuvent se retrouver proches sur ces 3 coordonnées (ici l'Ordinateur et l'Imprimante sont distants de seulement `0,008945`). Les modèles d'embeddings réels (768 à 1 536 dimensions) capturent bien plus de traits sémantiques distinctifs.

8. **Quel est le rôle du modèle d'IA dans la production des embeddings ?**  
   Un modèle d'embeddings (par exemple `BERT`, `sentence-transformers` ou `text-embedding-3`) convertit chaque texte (description, titre, requête) en un vecteur numérique encodant son sens. PostgreSQL/`pgvector` ne « comprend » pas le texte : il **stocke**, **indexe** et **compare** les vecteurs produits par le modèle.

---

## IV — G2-T8 et G2-T9 : Recherche vectorielle et stocks associés

**Script :** `Projet1_PostgreSQL/scripts/P1_06_vectoriel_stock_ANTOINE.sql`  
**Capture :** `Projet1_PostgreSQL/captures/P1_06_vectoriel_stock_ANTOINE_output.txt`

### G2-T8 — Produits similaires au produit 1 (`Ordinateur`, `[0.9, 0.1, 0.1]`)

Le produit de départ est exclu (`id_produit <> 1`). Résultats réels :

| Rang | `id_produit` | `libelle` | `prix` (FCFA) | `distance_similarite` |
|---:|---:|---|---:|---:|
| 1 | 2 | Imprimante | 85 000,00 | **0,008945** |
| 2 | 5 | Routeur | 45 000,00 | **0,025912** |
| 3 | 4 | Souris | 8 000,00 | **0,748933** |

À titre de vérification complète (sans `LIMIT`), le 4ᵉ produit est `Clavier` (`id=3`, `stock=30`, distance **`0,771084`**), ce qui confirme son exclusion du top 3.

### G2-T9 — Stocks des produits retournés (jointure explicite avec `produits`)

Les 3 produits les plus proches sont isolés dans une CTE `produits_similaires`, puis joints explicitement à `produits` (`JOIN produits p ON p.id_produit = ps.id_produit`) pour récupérer leur stock réel :

| `id_produit` | `libelle` | `prix` (FCFA) | `stock` (socle initial) | `distance_similarite` |
|---:|---|---:|---:|---:|
| 2 | Imprimante | 85 000,00 | **15** | 0,008945 |
| 5 | Routeur | 45 000,00 | **12** | 0,025912 |
| 4 | Souris | 8 000,00 | **40** | 0,748933 |

*Appui à G2-T10 (M5) :* bien que l'Imprimante soit le voisin le plus proche de l'Ordinateur (`0,008945`), ces deux produits ne sont pas fonctionnellement interchangeables (350 000 vs 85 000 FCFA, usage différent), et la distance cosinus n'informe jamais sur le stock réel. Après activation des déclencheurs de M4 et exécution des tests de M5, cette requête reflète immédiatement l'état courant des stocks.

> **Remarque de coordination pour M5 :** les valeurs commentées précédemment dans les brouillons (`0,0069`, `0,0123`, `0,0035`, `0,0118`, `0,7769`) étaient des estimations théoriques erronées. Les **valeurs réelles mesurées** dans PostgreSQL 18.4 + pgvector 0.8.6 sont celles figurant ci-dessus (`0,002037`, `0,002450`, `0,016784`, `0,008945`, `0,025912`, `0,748933` et `0,771084` pour le Clavier).

---

## Relecture croisée — M3 relit M2 (FADIMATOU SAIDOU)

Rejeu effectué de zéro sur le même cluster isolé PostgreSQL 18.4 (après `P1_01_socle_GULLIT.sql`) :

| Script rejoué | Code de sortie | Constat |
|---|---:|---|
| `P1_02_privileges_FADIMATOU.sql` | **0** | 5 rôles `NOLOGIN`, 5 comptes `LOGIN` non-`SUPERUSER`, `REVOKE CONNECT FROM PUBLIC`, privilèges conformes au moindre privilège (`UPDATE(statut)` colonne seule pour `role_logistique`, aucun `DELETE`). |
| `P1_02b_tests_privileges_FADIMATOU.sql` | **0** | Tous les cas vérifiés : `Routeur` 17 → 12, `INSERT` paiement `id=6`, erreurs `permission denied` attendues sur `SELECT paiements`, `DELETE paiements`, `UPDATE montant_total` et après `REVOKE UPDATE ON produits`. Remise en état finale confirmée (`postgres`). |
| `P1_05_requetes_FADIMATOU.sql` | **0** | G2-T6 : `Souris` 4 (3 cmd, stock 40), `Clavier` 3 (2 cmd, stock 30), `Ordinateur` 2 (2 cmd, stock 10), `Imprimante` 2 (2 cmd, stock 15), `Routeur` 0 (0 cmd, stock 12). G2-T7 : stock moyen `21,40` → Ordinateur (10), Routeur (12), Imprimante (15). |

**Avis M3 sur le lot M2 :** **VALIDÉ** — scripts propres, reproductibles et résultats conformes à `P1_LOT_M2_FADIMATOU.md`.

---

**Fichiers livrés par M3 (Projet 1) :**
- `Projet1_PostgreSQL/scripts/P1_03_pgvector_ANTOINE.sql`
- `Projet1_PostgreSQL/scripts/P1_06_vectoriel_stock_ANTOINE.sql`
- `Projet1_PostgreSQL/captures/P1_03_pgvector_ANTOINE_output.txt`
- `Projet1_PostgreSQL/captures/P1_06_vectoriel_stock_ANTOINE_output.txt`
- `Projet1_PostgreSQL/rapport/P1_LOT_M3_ANTOINE.md`
