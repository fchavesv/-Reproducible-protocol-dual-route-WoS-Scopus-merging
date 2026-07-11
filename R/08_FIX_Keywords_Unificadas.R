
# -------------------------------------------------------------------
# SCRIPT 08: FIX - Reconstrucción de Keywords Unificadas (KEY y KW_UNIFIED)
# -------------------------------------------------------------------
# Objetivo: Asegurar que el análisis de "All Keywords" refleje la limpieza
# aplicada a DE e ID en el Script 05.

# Cargar paquetes necesarios
if (!require("bibliometrix")) install.packages("bibliometrix")
if (!require("dplyr")) install.packages("dplyr")
library(bibliometrix)
library(dplyr)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
# Usamos el DATASET_MASTER como entrada.
ruta_datos_entrada <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_MASTER.RData")
# Creamos un nuevo archivo de salida para claridad y seguridad.
ruta_datos_salida <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_CONCEPTUAL.RData")


# 2. Cargar los datos master
if (!file.exists(ruta_datos_entrada)) {
  stop("Error: No se encontró DATASET_MASTER.RData. Verifica la ruta.")
}
load(ruta_datos_entrada)
print(paste("Dataset Master cargado:", nrow(M), "registros. Iniciando reconstrucción de Keywords..."))

# 3. Función de Fusión y Deduplicación Robusta
# Esta función opera a nivel de documento individual y maneja NAs elegantemente.
fusionar_y_deduplicar <- function(de, id) {
  
  # Convertir a vector. Si el campo es NA o está vacío, se convierte en un vector vacío (character(0)).
  # Esto es más robusto que pegar los NA y luego limpiarlos.
  # Aseguramos minúsculas para consistencia total.
  terminos_de <- if (is.na(de) || de == "") character(0) else tolower(trimws(unlist(strsplit(de, ";"))))
  terminos_id <- if (is.na(id) || id == "") character(0) else tolower(trimws(unlist(strsplit(id, ";"))))
  
  # Combinar todos los términos
  all_terms <- c(terminos_de, terminos_id)
  
  # Deduplicación Intra-Documento y eliminar posibles términos vacíos residuales
  unique_terms <- unique(all_terms[all_terms != ""])
  
  # Reconstruir la cadena
  if (length(unique_terms) == 0) return(NA_character_)
  # Bibliometrix espera ";" sin espacios
  return(paste(unique_terms, collapse = ";"))
}

# 4. Aplicación Vectorizada (Eficiente)
# Usamos mapply para aplicar la función a cada fila de manera eficiente.
print("Aplicando fusión y deduplicación (usando mapply, esto puede tomar un momento)...")
# Crear el nuevo campo unificado explícito
M$KW_UNIFIED <- mapply(fusionar_y_deduplicar, M$DE, M$ID)

# 5. Sobrescribir el campo KEY (Solución al problema de Biblioshiny)
M$KEY <- M$KW_UNIFIED
print("Campo interno KEY sobrescrito con los datos limpios.")

# 6. Guardado del Nuevo Dataset Conceptual
# Renombramos M a M_CONCEPTUAL para claridad en el archivo de salida
M_CONCEPTUAL <- M
save(M_CONCEPTUAL, file = ruta_datos_salida)

print("------------------------------------------------------")
print("¡Reconstrucción de Keywords completada exitosamente!")
print(paste("Dataset Conceptual guardado en:", ruta_datos_salida))
print("Ahora puedes usar 'All Keywords' o 'KW_UNIFIED' en Biblioshiny.")
print("------------------------------------------------------")
