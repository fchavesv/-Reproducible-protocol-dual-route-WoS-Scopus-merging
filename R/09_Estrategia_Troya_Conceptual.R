# -------------------------------------------------------------------
# SCRIPT 09: Estrategia del Caballo de Troya para Análisis Conceptual
# -------------------------------------------------------------------
# Objetivo: Forzar el uso de Keywords limpias y unificadas sobrescribiendo
# el campo estándar ID y borrando DE.

# Cargar paquetes necesarios
if (!require("bibliometrix")) install.packages("bibliometrix")
if (!require("dplyr")) install.packages("dplyr")
library(bibliometrix)
library(dplyr)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
# Entrada: El dataset master limpio
ruta_datos_entrada <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_MASTER.RData")
# Salida: El dataset final para análisis
ruta_datos_salida <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_ANALISIS_FINAL.RData")


# 2. Cargar los datos master (Objeto M)
if (!file.exists(ruta_datos_entrada)) {
  stop("Error: No se encontró DATASET_MASTER.RData. Verifica la ruta.")
}
load(ruta_datos_entrada)
print(paste("Dataset Master cargado. Iniciando Estrategia Troya..."))

# 3. Función de Fusión y Deduplicación (Robusta y validada)
fusionar_y_deduplicar <- function(de, id) {
  terminos_de <- if (is.na(de) || de == "") character(0) else tolower(trimws(unlist(strsplit(de, ";"))))
  terminos_id <- if (is.na(id) || id == "") character(0) else tolower(trimws(unlist(strsplit(id, ";"))))
  all_terms <- c(terminos_de, terminos_id)
  unique_terms <- unique(all_terms[all_terms != ""])
  if (length(unique_terms) == 0) return(NA_character_)
  return(paste(unique_terms, collapse = ";"))
}

# 4. Implementación de la Estrategia del Caballo de Troya
print("Calculando Keywords Unificadas (esto puede tomar un momento)...")
# Usamos mapply para aplicar la función a cada fila de manera eficiente.
Keywords_Unificadas_TEMP <- mapply(fusionar_y_deduplicar, M$DE, M$ID)

print("Aplicando transformación estructural...")
# 4.1. Reemplazar ID (Keywords Plus) con la fusión limpia
M$ID <- Keywords_Unificadas_TEMP

# 4.2. Borrar DE (Author Keywords) para evitar cualquier fusión interna
M$DE <- NA_character_

# 4.3. Eliminar o sobrescribir el campo KEY problemático (redundancia de seguridad)
M$KEY <- M$ID

print("Transformación completada. ID contiene todos los datos limpios y unificados. DE está vacío.")

# 5. Guardado del Dataset Final para Análisis
# Guardamos el objeto 'M'.
save(M, file = ruta_datos_salida)

print("------------------------------------------------------")
print("¡Estrategia del Caballo de Troya completada exitosamente!")
print(paste("Dataset final guardado en:", ruta_datos_salida))
print("INSTRUCCIONES: En Biblioshiny, usar 'Keywords Plus' (ID) para todo análisis conceptual.")
print("------------------------------------------------------")