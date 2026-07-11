# -------------------------------------------------------------------
# SCRIPT 17: Manual Override de Etiquetas de Autores (Solución Robusta)
# -------------------------------------------------------------------
# Objetivo: Limpiar las etiquetas de autores directamente en el archivo MAP.

# Cargar paquetes necesarios
if (!require("dplyr")) install.packages("dplyr")
if (!require("readr")) install.packages("readr")
if (!require("tools")) install.packages("tools")
library(dplyr)
library(readr)
library(tools)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_vosviewer <- paste0(ruta_base, "03_Resultados/VOSviewer/")

# -------------------------------------------------------------------
# !!! IMPORTANTE: AJUSTA ESTA LÍNEA AL NOMBRE DE TU ARCHIVO !!!
# Reemplaza 'T150' con el umbral que utilizaste (Ej. T200, T180).
archivo_mapa_entrada <- paste0(ruta_vosviewer, "Map_CitedAuthors_T213.txt")
# -------------------------------------------------------------------

# El nombre del archivo de salida se genera automáticamente basado en la entrada.
archivo_mapa_salida_limpio <- gsub(".txt$", "_CLEAN.txt", archivo_mapa_entrada)

# 2. Cargar el archivo MAP (Formato TSV)
if (!file.exists(archivo_mapa_entrada)) {
  stop(paste("Error: El archivo MAP de entrada no se encontró:", archivo_mapa_entrada, "\nVerifica que el nombre en la línea 27 sea correcto y que hayas guardado el mapa desde VOSviewer."))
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
print("Iniciando limpieza directa de etiquetas de autores...")

# La limpieza de autores es más simple: solo capitalización (Title Case).
df_map_limpio <- df_map %>%
  mutate(
    # Aplicamos Title Case robusto.
    label_final = tools::toTitleCase(tolower(label))
  )

# 4. Sobrescritura de la Columna 'label'
df_map_limpio$label <- df_map_limpio$label_final
df_map_export <- df_map_limpio %>%
  select(-label_final)

# 5. Exportación del Archivo MAP Limpio (Formato TSV)
# Usamos write_tsv para mantener el formato original que VOSviewer espera.
write_tsv(df_map_export, archivo_mapa_salida_limpio)

print("------------------------------------------------------")
print("¡Manual Override de Autores completado exitosamente!")
print(paste("Archivo MAP limpio guardado en:", archivo_mapa_salida_limpio))
print("INSTRUCCIONES: Abrir este nuevo archivo TXT limpio en VOSviewer (Paso 5).")
print("------------------------------------------------------")