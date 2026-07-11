# -------------------------------------------------------------------
# SCRIPT 16: Manual Override de Etiquetas en Archivo MAP (Solución Robusta)
# -------------------------------------------------------------------
# Objetivo: Leer el archivo MAP (TSV), limpiar las etiquetas directamente 
#           en la columna 'label' y guardar un nuevo archivo MAP limpio.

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

# Archivo de entrada (El archivo .txt guardado previamente desde VOSviewer)
# Asegúrate de que este archivo exista desde los pasos anteriores.
archivo_mapa_entrada <- paste0(ruta_vosviewer, "Map_CitedReferences_T80.txt")
# Archivo de salida (El nuevo archivo MAP con etiquetas limpias)
archivo_mapa_salida_limpio <- paste0(ruta_vosviewer, "Map_CitedReferences_T80_CLEAN.txt")

# 2. Cargar el archivo MAP (Formato TSV)
if (!file.exists(archivo_mapa_entrada)) {
  stop(paste("Error: El archivo MAP de entrada no se encontró:", archivo_mapa_entrada, "\nDebes guardar el mapa (File > Save) en VOSviewer antes de ejecutar este script."))
}

tryCatch({
  # Usamos read_tsv para leer archivos delimitados por tabuladores.
  df_map <- read_tsv(archivo_mapa_entrada, col_types = cols(.default = "c"), show_col_types = FALSE)
  print("Archivo MAP de entrada cargado exitosamente.")
}, error = function(e) {
  stop("Error al cargar el archivo MAP de entrada.")
})

# Estandarizar nombre de columna a 'label'
if (!"label" %in% names(df_map)) {
  if ("Label" %in% names(df_map)) {
    names(df_map)[names(df_map) == "Label"] <- "label"
  } else {
    stop("Error: No se encontró la columna 'label' o 'Label'.")
  }
}

# 3. Proceso de Limpieza (Aplicado directamente a la columna 'label')
print("Iniciando limpieza directa de etiquetas...")

df_map_limpio <- df_map %>%
  mutate(
    # Paso A: Capitalización (Title Case)
    label_capitalized = tools::toTitleCase(tolower(label)),
    
    # Paso B: Concisión (Eliminar V/P y todo lo que sigue)
    # Regex para eliminar ", V[numeros]" o ", P[numeros]" y cualquier texto posterior (ej. DOI).
    label_concise = gsub(",\\s*[VP][0-9]+.*", "", label_capitalized),
    
    # Paso C: Limpieza final (espacios extra)
    label_final = trimws(label_concise)
  )

# 4. Sobrescritura de la Columna 'label'
# Reemplazamos la columna original con la versión limpia final.
df_map_limpio$label <- df_map_limpio$label_final

# Eliminamos las columnas temporales usadas para la limpieza.
df_map_export <- df_map_limpio %>%
  select(-label_capitalized, -label_concise, -label_final)

# 5. Exportación del Archivo MAP Limpio (Formato TSV)
# Usamos write_tsv para mantener el formato original que VOSviewer espera.
write_tsv(df_map_export, archivo_mapa_salida_limpio)

print("------------------------------------------------------")
print("¡Manual Override completado exitosamente!")
print(paste("Archivo MAP limpio guardado en:", archivo_mapa_salida_limpio))
print("INSTRUCCIONES: Abrir este nuevo archivo TXT en VOSviewer (Paso 2).")
print("------------------------------------------------------")