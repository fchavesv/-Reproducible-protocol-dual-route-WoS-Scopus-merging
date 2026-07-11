# -------------------------------------------------------------------
# SCRIPT 10: Calibración Temática Programática (Exclusión Estratégica)
# -------------------------------------------------------------------
# Objetivo: Remover términos ubicuos (God Clusters) directamente del dataset
# para revelar la estructura temática subyacente, superando las fallas de la GUI.

# Cargar paquetes necesarios
if (!require("bibliometrix")) install.packages("bibliometrix")
if (!require("dplyr")) install.packages("dplyr")
library(bibliometrix)
library(dplyr)

# 1. Configuración de Rutas y Términos
ruta_base <- "C:/Tesis_Bibliometria/"
# Entrada: El dataset final validado (donde ID contiene todo limpio y unificado)
ruta_datos_entrada <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_ANALISIS_FINAL.RData")
# Salida: El dataset calibrado (sin términos dominantes)
ruta_datos_salida <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_TEMATICO_CALIBRADO.RData")

# Definir términos a excluir (en minúsculas y exactos)
terminos_a_excluir <- c("adsorption", "heavy metal")

# 2. Cargar los datos (Objeto M)
load(ruta_datos_entrada)
print("Dataset cargado. Iniciando exclusión quirúrgica programática...")

# 3. Función de Exclusión Robusta
# Esta función procesa una celda del campo ID y remueve los términos especificados.
remover_terminos <- function(celda, exclusiones) {
  if (is.na(celda) || celda == "") return(NA_character_)
  
  # Dividir por ";", limpiar espacios (ya están en minúsculas)
  terminos <- trimws(unlist(strsplit(celda, ";")))
  
  # Filtrar: mantener solo los términos que NO están en la lista de exclusiones
  terminos_filtrados <- terminos[!terminos %in% exclusiones]
  
  # Reconstruir la cadena
  if (length(terminos_filtrados) == 0) return(NA_character_)
  return(paste(terminos_filtrados, collapse = ";"))
}

# 4. Aplicación Vectorizada
print(paste("Removiendo:", paste(terminos_a_excluir, collapse=", "), "..."))

# Aplicamos la función al campo ID (nuestro campo unificado) usando sapply
M$ID <- sapply(M$ID, remover_terminos, exclusiones = terminos_a_excluir)

# También actualizamos KEY por seguridad
M$KEY <- M$ID

# 5. Manejo de Registros Vacíos (Rigor Metodológico)
# Algunos artículos pueden quedar sin palabras clave si solo usaban los términos excluidos.
# Los removemos del análisis temático para asegurar que el análisis se enfoque en el contenido especializado.
nrow_original <- nrow(M)
M <- M %>% filter(!is.na(ID) & ID != "")
nrow_final <- nrow(M)
print("Exclusión completada.")
print(paste("Registros originales:", nrow_original, ". Registros finales (con keywords especializadas):", nrow_final))
print(paste(nrow_original - nrow_final, "registros fueron excluidos por no tener keywords más allá de 'adsorption' o 'heavy metal'."))

# 6. Guardado del Dataset Calibrado
# Guardamos el objeto 'M'.
save(M, file = ruta_datos_salida)

print("------------------------------------------------------")
print("¡Calibración Temática Programática completada exitosamente!")
print(paste("Dataset calibrado guardado en:", ruta_datos_salida))
print("INSTRUCCIONES: Usar este dataset para Thematic Map y Evolution.")
print("------------------------------------------------------")