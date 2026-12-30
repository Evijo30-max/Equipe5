# =====================================================================
# PROJET 3 - Script 01 - Partie A : ACP normee (A3 a A7)
# Responsable : M2 - FADIMATOU SAIDOU     Relecteur : M4 - ABBO
# Prerequis : donnees_prep.rds (script P3_00 de GULLIT), dans ce dossier.
# Execution : ouvrir ce script dans RStudio, puis
#   Session > Set Working Directory > To Source File Location,
#   et cliquer sur "Source".
# Les graphiques sont enregistres dans le dossier captures du projet.
# =====================================================================

library(FactoMineR)
library(factoextra)
library(ggplot2)

dossier_captures <- file.path("..", "captures")
dir.create(dossier_captures, showWarnings = FALSE)
sauver <- function(g, nom) {
  print(g)
  ggsave(file.path(dossier_captures, paste0(nom, ".png")), g, width = 8, height = 6, dpi = 150)
}

donnees_prep <- readRDS("donnees_prep.rds")
vars_quant <- c("Age", "Anciennete_mois", "Heures_connexion_jour",
                "Volume_donnees_Go_mois", "Depenses_FCFA_mois",
                "Nb_services", "Nb_reclamations_mois")
X <- donnees_prep[, vars_quant]            # identifiant exclu (A1)
rownames(X) <- donnees_prep$ID_Client       # pour afficher CL001, CL002... sur les cartes

# ---------------------------------------------------------------------
# A3. ACP normee (variables centrees-reduites : scale.unit = TRUE)
# ---------------------------------------------------------------------
# Pourquoi reduire ? Les unites et les dispersions sont tres differentes :
round(sapply(X, sd), 2)                     # de 0,96 (reclamations) a 4790 (FCFA)
res_acp <- PCA(X, scale.unit = TRUE, graph = FALSE, ncp = 7)

# ---------------------------------------------------------------------
# A4. Valeurs propres, variance expliquee, nombre d'axes
# ---------------------------------------------------------------------
round(res_acp$eig, 2)
sauver(fviz_eig(res_acp, addlabels = TRUE, choice = "eigenvalue",
                main = "A4 - Valeurs propres (critere de Kaiser : > 1)") +
         geom_hline(yintercept = 1, linetype = "dashed", colour = "red"),
       "P3_A4_valeurs_propres")
sauver(fviz_eig(res_acp, addlabels = TRUE,
                main = "A4 - Pourcentage de variance expliquee par axe"),
       "P3_A4_eboulis")
nb_axes <- sum(res_acp$eig[, "eigenvalue"] > 1)          # Kaiser -> 3
cat("Axes retenus (Kaiser) :", nb_axes, "- inertie cumulee :",
    round(res_acp$eig[nb_axes, 3], 1), "%\n")

# ---------------------------------------------------------------------
# A5. Cercle des correlations, contributions, cos2
# ---------------------------------------------------------------------
sauver(fviz_pca_var(res_acp, axes = c(1, 2), col.var = "contrib", repel = TRUE,
                    gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
                    title = "A5 - Cercle des correlations, plan 1-2 (couleur = contribution)"),
       "P3_A5_cercle_axes12")
sauver(fviz_pca_var(res_acp, axes = c(1, 3), col.var = "contrib", repel = TRUE,
                    gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
                    title = "A5 - Cercle des correlations, plan 1-3"),
       "P3_A5_cercle_axes13")
round(res_acp$var$coord[, 1:nb_axes], 3)     # correlations variables / axes
round(res_acp$var$contrib[, 1:nb_axes], 2)   # contributions en %
round(res_acp$var$cos2[, 1:nb_axes], 3)      # qualite de representation
round(cor(X), 2)                             # matrice des correlations (appui)

# ---------------------------------------------------------------------
# A6. Projection des individus
# ---------------------------------------------------------------------
sauver(fviz_pca_ind(res_acp, repel = FALSE, col.ind = "cos2",
                    gradient.cols = c("grey75", "#2E9FDF", "#FC4E07"),
                    title = "A6 - Projection des clients sur le plan 1-2 (couleur = cos2)"),
       "P3_A6_individus")
sauver(fviz_pca_biplot(res_acp, geom.ind = "point", repel = TRUE,
                       col.ind = "grey60", col.var = "#FC4E07",
                       title = "A6 - Biplot clients / variables"),
       "P3_A6_biplot")
sauver(fviz_pca_ind(res_acp, geom = "point", habillage = factor(donnees_prep$Type_abonnement),
                    addEllipses = TRUE, ellipse.level = 0.95,
                    title = "A6 - Clients selon le type d'abonnement (variable illustrative)"),
       "P3_A6_individus_abonnement")
coord <- res_acp$ind$coord
round(sort(coord[, 1], decreasing = TRUE)[1:5], 2)   # extremes droite axe 1
round(sort(coord[, 1])[1:5], 2)                      # extremes gauche axe 1
round(sort(coord[, 2], decreasing = TRUE)[1:5], 2)   # extremes haut axe 2
round(sort(coord[, 2])[1:5], 2)                      # extremes bas axe 2
# Profil moyen des 10 clients les plus a droite / a gauche de l'axe 1
droite <- names(sort(coord[, 1], decreasing = TRUE))[1:10]
gauche <- names(sort(coord[, 1]))[1:10]
round(rbind(droite_axe1 = colMeans(X[droite, ]), moyenne = colMeans(X),
            gauche_axe1 = colMeans(X[gauche, ])), 1)

# A7 : conclusions -> voir rapport/P3_LOT_M2_FADIMATOU.md

# Transmission a M4 (partie C) et au module Groupe 2
saveRDS(list(res_acp = res_acp, nb_axes = nb_axes), "res_acp.rds")
cat("res_acp.rds enregistre.\n")
