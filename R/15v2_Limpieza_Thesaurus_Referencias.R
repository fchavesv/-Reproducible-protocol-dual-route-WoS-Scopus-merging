# -------------------------------------------------------------------
# SCRIPT 15v2: Limpieza de Tesauro desde Archivo MAP (VOSviewer 1.6.20+)
# -------------------------------------------------------------------
# Objetivo: Leer el archivo MAP (TSV), limpiar etiquetas y exportar Tesauro (CSV).

# Cargar paquetes necesarios
if (!require("dplyr")) install.packages("dplyr")
if (!require("readr")) install.packages("readr")
if (!require("stringr")) install.packages("stringr")
if (!require("tools")) install.packages("tools")
library(dplyr)
library(readr)
library(stringr)
library(tools)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_vosviewer <- paste0(ruta_base, "03_Resultados/VOSviewer/")

# Verificar y crear directorio si es necesario
if (!dir.exists(ruta_vosviewer)) {
  dir.create(ruta_vosviewer, recursive = TRUE)
  print(paste("Directorio creado (si no existía):", ruta_vosviewer))
}

# Archivo de entrada (El archivo .txt guardado desde VOSviewer)
archivo_mapa_entrada <- paste0(ruta_vosviewer, "Map_CitedReferences_T80.txt")
# Archivo de salida (El tesauro limpio en formato CSV)
archivo_thesaurus_salida <- paste0(ruta_vosviewer, "Thesaurus_CitedReferences_CLEAN.csv")

# 2. Cargar el archivo MAP (Formato TSV - Tab-Separated Values)
if (!file.exists(archivo_mapa_entrada)) {
  stop(paste("Error: El archivo MAP no se encontró:", archivo_mapa_entrada, "\nAsegúrate de haberlo guardado correctamente en el Paso 1."))
}

tryCatch({
  # Usamos read_tsv para leer archivos delimitados por tabuladores.
  df_raw <- read_tsv(archivo_mapa_entrada, col_types = cols(.default = "c"), show_col_types = FALSE)
  print("Archivo MAP cargado exitosamente.")
}, error = function(e) {
  stop("Error al cargar el archivo MAP. Verifica el formato.")
})

# Verificar la columna 'label' (VOSviewer suele usar minúsculas)
if (!"label" %in% names(df_raw)) {
  if ("Label" %in% names(df_raw)) {
    names(df_raw)[names(df_raw) == "Label"] <- "label" # Estandarizar a minúsculas
  } else {
    stop("Error: No se encontró la columna 'label' o 'Label' en el archivo MAP.")
  }
}

# 3. Proceso de Limpieza
df_clean <- df_raw %>%
  mutate(
    # Usamos la columna 'label' como base
    Label_Original = label,
    
    # Paso A: Capitalización (Title Case)
    # Primero a minúsculas, luego formato de título robusto.
    Replace_by_Capitalized = tools::toTitleCase(tolower(Label_Original)),
    
    # Paso B: Concisión (Eliminar información redundante V/P y todo lo que sigue)
    # Regex para eliminar ", V[numeros]" o ", P[numeros]" y cualquier texto posterior.
    # Esto asegura la máxima concisión (Autor, Año, Revista).
    Replace_by_Concise = gsub(",\\s*[VP][0-9]+.*", "", Replace_by_Capitalized),
    
    # Paso C: Limpieza final (espacios extra)
    Replace_by_Final = trimws(Replace_by_Concise)
  )

# 4. Preparación del Formato Final del Tesauro
# VOSviewer requiere un CSV con dos columnas: Label (original) y Replace by (limpio final).
df_thesaurus_final <- df_clean %>%
  select(Label = Label_Original, `Replace by` = Replace_by_Final) %>%
  distinct() # Asegurar que las entradas sean únicas

# 5. Exportación del Tesauro Limpio (Formato CSV)
write_csv(df_thesaurus_final, archivo_thesaurus_salida)

print("------------------------------------------------------")
print("¡Limpieza del Tesauro completada exitosamente (v2)!")
print(paste("Tesauro limpio guardado en:", archivo_thesaurus_salida))
print("INSTRUCCIONES: Continuar con el Paso 3 en VOSviewer.")
print("------------------------------------------------------")