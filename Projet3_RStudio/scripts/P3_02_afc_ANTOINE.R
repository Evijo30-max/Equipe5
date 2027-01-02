#!/usr/bin/env Rscript
# ============================================================
# P3_02_afc_ANTOINE.R
# Projet 3 — RStudio (Partie B : AFC) — ITT3-IR
#
# Tâches : B1 (tableau de contingence), B2 (profils lignes/colonnes),
#          B3 (AFC + inertie expliquée + test du Chi-2),
#          B4 (interprétation des axes et carte factorielle),
#          B5 (effectifs, contributions et cos²),
#          B6 (conclusion prudente — association ≠ causalité)
#
# Responsable : M3 — NGUEGNI ONGOLO ANTOINE
# Relecteur   : M5 — EVINA MBAHO ERIC
# Pré-requis  :
#   - M1 a livré `donnees_prep.rds` (120 clients CamerDigital).
#   - Packages `FactoMineR`, `factoextra`, `ggplot2`, `gridExtra`.
#
# Exécution (depuis Projet3_RStudio/scripts/) :
#   Rscript P3_02_afc_ANTOINE.R
#
# Sorties :
#   - scripts/res_afc.rds  (transmis à M5 pour la Partie D)
#   - captures/P3_02_afc_ANTOINE_output.txt
#   - captures/P3_B1_tableau_contingence.png
#   - captures/P3_B2_profils.png
#   - captures/P3_B3_inertie.png
#   - captures/P3_B4_biplot.png
#   - captures/P3_B5_cos2_contrib.png
# ============================================================

suppressPackageStartupMessages({
  library(FactoMineR)
  library(factoextra)
  library(ggplot2)
  library(gridExtra)
})

options(width = 100)
set.seed(2026)

DIR_CAPTURES <- file.path("..", "captures")
if (!dir.exists(DIR_CAPTURES)) dir.create(DIR_CAPTURES, recursive = TRUE)

fichier_log <- file.path(DIR_CAPTURES, "P3_02_afc_ANTOINE_output.txt")
con_log <- file(fichier_log, open = "wt", encoding = "UTF-8")
sink(con_log, split = TRUE)
on.exit({
  sink()
  close(con_log)
}, add = TRUE)

sauver_plot <- function(p, nom_fichier, width = 9, height = 6, dpi = 150) {
  chemin <- file.path(DIR_CAPTURES, nom_fichier)
  ggsave(chemin, plot = p, width = width, height = height, dpi = dpi, bg = "white")
  cat("[CAPTURE] ", nom_fichier, "\n", sep = "")
}

# ------------------------------------------------------------
# 0. Charger les données préparées par M1
# ------------------------------------------------------------
donnees_prep <- readRDS("donnees_prep.rds")
cat("=== P3_02_afc_ANTOINE.R — AFC (Categorie_socioprofessionnelle x Satisfaction) ===\n")
cat("Version de R :", R.version.string, "\n")
cat("Dimensions de donnees_prep :", nrow(donnees_prep), "x", ncol(donnees_prep), "\n")
cat("Valeurs manquantes restantes :", sum(is.na(donnees_prep)), "\n\n")

stopifnot("Categorie_socioprofessionnelle" %in% names(donnees_prep))
stopifnot("Satisfaction" %in% names(donnees_prep))

donnees_prep$Categorie_socioprofessionnelle <-
  factor(donnees_prep$Categorie_socioprofessionnelle)
donnees_prep$Satisfaction <-
  factor(donnees_prep$Satisfaction, levels = c("Faible", "Moyenne", "Elevee"))

# ============================================================
# B1 — Tableau de contingence et effectifs marginaux
# ============================================================
tab_afc <- table(donnees_prep$Categorie_socioprofessionnelle,
                 donnees_prep$Satisfaction)

cat("--- B1 — Tableau de contingence (avec totaux marginaux) ---\n")
print(addmargins(tab_afc))
cat("\n")

df_tab <- as.data.frame(tab_afc)
names(df_tab) <- c("Categorie", "Satisfaction", "Effectif")
df_tab$Pct_total <- round(100 * df_tab$Effectif / sum(tab_afc), 1)
df_tab$Label <- paste0(df_tab$Effectif, "\n(", df_tab$Pct_total, " %)")

p_b1 <- ggplot(df_tab, aes(x = Satisfaction, y = Categorie, fill = Effectif)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = Label), size = 4.5, fontface = "bold", color = "#1f2937") +
  scale_fill_gradient(low = "#e0f2fe", high = "#0284c7", name = "Effectif") +
  labs(
    title = "B1 — Tableau de contingence (n = 120 clients)",
    subtitle = "Croisement Categorie_socioprofessionnelle x Satisfaction",
    x = "Niveau de satisfaction",
    y = "Catégorie socioprofessionnelle"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), plot.title = element_text(face = "bold"))
sauver_plot(p_b1, "P3_B1_tableau_contingence.png", width = 8, height = 5.5)

# ============================================================
# B2 — Profils lignes et colonnes
# ============================================================
profils_lignes <- prop.table(tab_afc, margin = 1) * 100
profils_colonnes <- prop.table(tab_afc, margin = 2) * 100

cat("\n--- B2 — Profils LIGNES (en %, par catégorie socioprofessionnelle) ---\n")
print(round(profils_lignes, 1))
cat("\n--- B2 — Profils COLONNES (en %, par niveau de satisfaction) ---\n")
print(round(profils_colonnes, 1))
cat("\n")

df_pl <- as.data.frame(profils_lignes)
names(df_pl) <- c("Categorie", "Satisfaction", "Pourcentage")

p_b2_lignes <- ggplot(df_pl, aes(x = Categorie, y = Pourcentage, fill = Satisfaction)) +
  geom_col(position = "stack", width = 0.7) +
  geom_text(aes(label = paste0(round(Pourcentage, 1), "%")),
            position = position_stack(vjust = 0.5), size = 3.3, color = "white", fontface = "bold") +
  scale_fill_manual(values = c("Faible" = "#dc2626", "Moyenne" = "#f59e0b", "Elevee" = "#16a34a")) +
  coord_flip() +
  labs(
    title = "Profils lignes (%)",
    subtitle = "Répartition de la satisfaction dans chaque catégorie",
    x = NULL, y = "Part (%)", fill = "Satisfaction"
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom", plot.title = element_text(face = "bold"))

df_pc <- as.data.frame(profils_colonnes)
names(df_pc) <- c("Categorie", "Satisfaction", "Pourcentage")

p_b2_cols <- ggplot(df_pc, aes(x = Satisfaction, y = Pourcentage, fill = Categorie)) +
  geom_col(position = "stack", width = 0.65) +
  geom_text(aes(label = paste0(round(Pourcentage, 1), "%")),
            position = position_stack(vjust = 0.5), size = 3.3, color = "white", fontface = "bold") +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Profils colonnes (%)",
    subtitle = "Répartition des catégories dans chaque niveau de satisfaction",
    x = NULL, y = "Part (%)", fill = "Catégorie"
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom", plot.title = element_text(face = "bold"))

p_b2 <- arrangeGrob(p_b2_lignes, p_b2_cols, ncol = 2,
                    top = "B2 — Profils lignes et profils colonnes (Categorie x Satisfaction)")
sauver_plot(p_b2, "P3_B2_profils.png", width = 12, height = 5.5)

# ============================================================
# B3 — AFC, inertie expliquée et test d'indépendance du Chi-2
# ============================================================
# Remarque : le nombre maximal d'axes non nuls vaut min(r - 1, c - 1) = min(3, 2) = 2.
# L'inertie totale de l'AFC vaut Phi² = Chi² / n (et non 1) ; ce sont les
# pourcentages de variance cumulés qui atteignent 100 % sur les 2 axes.
res_afc <- CA(tab_afc, graph = FALSE)
chi2_test <- suppressWarnings(chisq.test(tab_afc))
set.seed(2026)
chi2_sim <- chisq.test(tab_afc, simulate.p.value = TRUE, B = 10000)
n_total <- sum(tab_afc)
inertie_totale <- sum(res_afc$eig[, "eigenvalue"])
v_cramer <- sqrt(unname(chi2_test$statistic) / (n_total * (min(nrow(tab_afc), ncol(tab_afc)) - 1)))

cat("\n--- B3 — Test du Chi-2 d'indépendance et V de Cramér ---\n")
cat(sprintf("Chi² = %.4f | ddl = %d | p-value asymptotique = %.4f\n",
            unname(chi2_test$statistic), unname(chi2_test$parameter), chi2_test$p.value))
cat(sprintf("p-value simulée (B = 10 000, graine = 2026) = %.4f\n", chi2_sim$p.value))
cat(sprintf("Inertie totale (Phi² = Chi² / n) = %.6f\n", inertie_totale))
cat(sprintf("V de Cramér = %.4f\n", v_cramer))
cat("Effectifs théoriques sous indépendance :\n")
print(round(chi2_test$expected, 2))
cat(sprintf("Cellules avec effectif théorique < 5 : %d (seuil minimal = %.2f)\n",
            sum(chi2_test$expected < 5), min(chi2_test$expected)))

cat("\n--- B3 — Valeurs propres et inertie expliquée ---\n")
print(round(res_afc$eig, 6))
cat(sprintf("Seuil moyen (inertie totale / 2 axes) = %.6f (soit 50,0 %%)\n", inertie_totale / 2))
cat("Cumul sur axes 1-2 :", round(res_afc$eig[2, "cumulative percentage of variance"], 2), "%\n\n")

p_b3 <- fviz_eig(
  res_afc,
  choice = "variance",
  addlabels = TRUE,
  barfill = "#0284c7",
  barcolor = "#0369a1",
  main = "B3 — AFC : pourcentage d'inertie expliquée par axe",
  xlab = "Axes factoriels",
  ylab = "Pourcentage d'inertie expliquée (%)"
) +
  geom_hline(yintercept = 50, linetype = "dashed", color = "#dc2626") +
  annotate("text", x = 2.35, y = 53, label = "Moyenne (50 %)", color = "#dc2626", size = 3.5) +
  theme_minimal(base_size = 12)
sauver_plot(p_b3, "P3_B3_inertie.png", width = 8, height = 5.5)

# ============================================================
# B4 — Interprétation des axes et carte factorielle (biplot)
# ============================================================
cat("\n--- B4 — Coordonnées factorielles (axes 1-2) ---\n")
cat("Modalités lignes (Catégories socioprofessionnelles) :\n")
print(round(res_afc$row$coord, 4))
cat("\nModalités colonnes (Niveaux de satisfaction) :\n")
print(round(res_afc$col$coord, 4))
cat("\n")

p_b4 <- fviz_ca_biplot(
  res_afc,
  axes = c(1, 2),
  map = "symmetric",
  repel = TRUE,
  title = "B4 — AFC : carte factorielle (symétrique, 100 % de l'inertie)"
) +
  labs(
    subtitle = sprintf("Dim 1 (%.1f %%) + Dim 2 (%.1f %%) | Chi² = %.2f, p = %.3f",
                       res_afc$eig[1, 2], res_afc$eig[2, 2],
                       unname(chi2_test$statistic), chi2_test$p.value),
    x = sprintf("Dim 1 (%.1f %%)", res_afc$eig[1, 2]),
    y = sprintf("Dim 2 (%.1f %%)", res_afc$eig[2, 2])
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))
sauver_plot(p_b4, "P3_B4_biplot.png", width = 9, height = 6.5)

# ============================================================
# B5 — Effectifs marginaux, contributions, cos² et résidus
# ============================================================
cat("\n--- B5 — Effectifs marginaux et poids ---\n")
poids_lignes <- data.frame(
  Effectif = as.integer(rowSums(tab_afc)),
  Poids_pct = round(100 * rowSums(tab_afc) / n_total, 1)
)
print(poids_lignes)
cat("\n")
poids_colonnes <- data.frame(
  Effectif = as.integer(colSums(tab_afc)),
  Poids_pct = round(100 * colSums(tab_afc) / n_total, 1)
)
print(poids_colonnes)

cat("\n--- B5 — Qualité de représentation (cos²) ---\n")
cat("Lignes (somme cos² axes 1-2 = 1 car le plan porte 100 % de l'inertie) :\n")
print(round(res_afc$row$cos2, 3))
cat("\nColonnes :\n")
print(round(res_afc$col$cos2, 3))

cat("\n--- B5 — Contributions à l'inertie des axes (%) ---\n")
cat("Lignes (seuil moyen = 100 / 4 = 25,0 %) :\n")
print(round(res_afc$row$contrib, 2))
cat("\nColonnes (seuil moyen = 100 / 3 = 33,3 %) :\n")
print(round(res_afc$col$contrib, 2))

cat("\n--- B5 — Résidus standardisés ajustés du Chi-2 ---\n")
print(round(chi2_test$stdres, 2))
cat("\n")

df_row_c2 <- rbind(
  data.frame(Modalite = rownames(res_afc$row$cos2), Type = "Catégorie",
             Dim = "Dim 1", Cos2 = res_afc$row$cos2[, 1], Contrib = res_afc$row$contrib[, 1]),
  data.frame(Modalite = rownames(res_afc$row$cos2), Type = "Catégorie",
             Dim = "Dim 2", Cos2 = res_afc$row$cos2[, 2], Contrib = res_afc$row$contrib[, 2])
)
df_col_c2 <- rbind(
  data.frame(Modalite = rownames(res_afc$col$cos2), Type = "Satisfaction",
             Dim = "Dim 1", Cos2 = res_afc$col$cos2[, 1], Contrib = res_afc$col$contrib[, 1]),
  data.frame(Modalite = rownames(res_afc$col$cos2), Type = "Satisfaction",
             Dim = "Dim 2", Cos2 = res_afc$col$cos2[, 2], Contrib = res_afc$col$contrib[, 2])
)
df_metrics <- rbind(df_row_c2, df_col_c2)

p_b5_cos2 <- ggplot(df_metrics, aes(x = Modalite, y = Cos2, fill = Dim)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.65) +
  geom_hline(yintercept = 0.5, linetype = "dashed", color = "#374151") +
  facet_wrap(~Type, scales = "free_x") +
  scale_fill_manual(values = c("Dim 1" = "#0284c7", "Dim 2" = "#f59e0b")) +
  labs(title = "Qualité de représentation (cos²)", y = "cos²", x = NULL, fill = "Axe") +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1), legend.position = "bottom",
        plot.title = element_text(face = "bold"))

p_b5_ctr <- ggplot(df_metrics, aes(x = Modalite, y = Contrib, fill = Dim)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.65) +
  facet_wrap(~Type, scales = "free_x") +
  scale_fill_manual(values = c("Dim 1" = "#0284c7", "Dim 2" = "#f59e0b")) +
  labs(title = "Contributions à l'inertie (%)", y = "Contribution (%)", x = NULL, fill = "Axe") +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1), legend.position = "bottom",
        plot.title = element_text(face = "bold"))

p_b5 <- arrangeGrob(p_b5_cos2, p_b5_ctr, ncol = 2,
                    top = "B5 — Cos² et contributions des modalités (axes 1 et 2)")
sauver_plot(p_b5, "P3_B5_cos2_contrib.png", width = 12, height = 5.5)

# ============================================================
# B6 — Conclusion prudente (association ≠ causalité)
# ============================================================
cat("\n--- B6 — Conclusion prudente ---\n")
cat("1. Sur l'échantillon (n = 120), la carte AFC suggère un contraste\n")
cat("   entre Entrepreneur (47,8 % de satisfaction faible, résidu +2,31)\n")
cat("   et Etudiant (31,0 % de satisfaction élevée).\n")
cat("2. Toutefois, le test global du Chi-2 n'est PAS significatif au seuil\n")
cat(sprintf("   de 5 %% (Chi² = %.4f, ddl = 6, p = %.4f, p simulée = %.4f, V = %.4f).\n",
            unname(chi2_test$statistic), chi2_test$p.value, chi2_sim$p.value, v_cramer))
cat("3. Une cellule a un effectif théorique légèrement < 5 (4,98) et les\n")
cat("   effectifs par catégorie restent modestes (23 à 43 clients).\n")
cat("4. Surtout, une ASSOCIATION statistique n'implique JAMAIS une CAUSALITÉ :\n")
cat("   des facteurs confondants non contrôlés (âge, dépenses, réclamations,\n")
cat("   type d'abonnement, ville) peuvent expliquer la tendance observée.\n\n")

# ============================================================
# Sauvegarde de res_afc pour M5 (Partie D — AFC + K-means)
# ============================================================
saveRDS(res_afc, "res_afc.rds")
cat("[ENVOI À M5] res_afc sauvegardé dans scripts/res_afc.rds (",
    file.size("res_afc.rds"), " octets)\n", sep = "")
cat("=== FIN P3_02_afc_ANTOINE.R ===\n")
