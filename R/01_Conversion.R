library(bibliometrix)
library(dplyr)
library(readr)

# !! IMPORTANTE: Cambia esta ruta a tu directorio principal !!
ruta_base <- "C:/Users/TuUsuario/Documents/Tesis_Bibliometria/"

# --- 1. Cargar Datos Estructurales (Integridad de Citas) ---

# 1.1 WOS Estructural (Plain Text)
ruta_wos_pt <- paste0(ruta_base, "01_Datos_Originales/WOS_PlainText/")
archivos_wos_pt <- list.files(path = ruta_wos_pt, pattern = "\\.txt$", full.names = TRUE)
if (length(archivos_wos_pt) > 0) {
  M_WOS_Estructural <- convert2df(file = archivos_wos_pt, dbsource = "wos", format = "plaintext")
  save(M_WOS_Estructural, file = paste0(ruta_base, "02_Datos_Procesados/Estructurales/WOS_Estructural.RData"))
  print("WOS Estructural cargado.")
} else {
  print("Error: No se encontraron archivos .txt de WOS.")
}

# 1.2 SCOPUS Estructural (CSV)
ruta_scopus_csv <- paste0(ruta_base, "01_Datos_Originales/SCOPUS/scopus_estructural.csv")
if (file.exists(ruta_scopus_csv)) {
  M_SCOPUS_Estructural <- convert2df(file = ruta_scopus_csv, dbsource = "scopus", format = "csv")
  save(M_SCOPUS_Estructural, file = paste0(ruta_base, "02_Datos_Procesados/Estructurales/SCOPUS_Estructural.RData"))
  print("SCOPUS Estructural cargado.")
} else {
  print("Error: No se encontró el archivo CSV de SCOPUS.")
}

# --- 2. Cargar Datos Temáticos (Para Fusión) ---

# 2.1 WOS Temático (BibTeX)
ruta_wos_bib <- paste0(ruta_base, "01_Datos_Originales/WOS_BibTex/")
archivos_wos_bib <- list.files(path = ruta_wos_bib, pattern = "\\.bib$", full.names = TRUE)
M_WOS_Tematico <- convert2df(file = archivos_wos_bib, dbsource = "wos", format = "bibtex")

# 2.2 Scopus Temático (BibTeX)
ruta_scopus_bib <- paste0(ruta_base, "01_Datos_Originales/SCOPUS/scopus_tematico.bib")
M_SCOPUS_Tematico <- convert2df(file = ruta_scopus_bib, dbsource = "scopus", format = "bibtex")

print("Fase 2 completada: Todos los datos convertidos.")