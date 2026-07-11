# -------------------------------------------------------------------
# SCRIPT MAESTRO DE LIMPIEZA PROGRAMÁTICA (IMPLEMENTACIÓN MANUAL ROBUSTA)
# Independiente de funciones internas de bibliometrix. Utiliza operaciones vectorizadas.
# -------------------------------------------------------------------

# Cargar paquetes necesarios
if (!require("bibliometrix")) install.packages("bibliometrix")
if (!require("dplyr")) install.packages("dplyr")
if (!require("readr")) install.packages("readr")
if (!require("stringr")) install.packages("stringr")

library(bibliometrix)
library(dplyr)
library(readr)
library(stringr)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos_brutos <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_TEMATICO_FINAL.RData")
ruta_limpieza <- paste0(ruta_base, "05_Thesaurus_Limpieza/")
ruta_datos_master <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_MASTER.RData")

# Cargar los datos brutos
load(ruta_datos_brutos)
print(paste("Datos brutos cargados:", nrow(M), "registros. Iniciando limpieza manual robusta..."))

# 2. Preparación de Metadatos Adicionales
if (!"AU_UN" %in% names(M)) {
  M <- metaTagExtraction(M, Field = "AU_UN", aff.disamb = FALSE)
}
if (!"AU_CO" %in% names(M)) {
  M <- metaTagExtraction(M, Field = "AU_CO")
  print("Campo AU_CO (Países) generado.")
}

# 3. Función Auxiliar para Leer CSV Robustamente (Auto-detecta delimitador)
leer_reglas_csv <- function(path) {
  if (is.null(path) || !file.exists(path)) return(NULL)
  
  # Intenta leer con coma (CSV estándar)
  df <- tryCatch(read_csv(path, col_types = cols(.default = "c"), show_col_types = FALSE), warning = function(w) NULL, error = function(e) NULL)
  
  # Si falla, tiene solo una columna (indicativo de delimitador incorrecto), o está vacío, intenta con punto y coma (CSV2)
  # Se añade la condición (ncol(df) < 1 && nrow(df) == 0) para manejar archivos vacíos correctamente.
  if (is.null(df) || (ncol(df) <= 1 && nrow(df) > 0) || (ncol(df) < 1 && nrow(df) == 0)) {
    df <- tryCatch(read_csv2(path, col_types = cols(.default = "c"), show_col_types = FALSE), warning = function(w) NULL, error = function(e) NULL)
  }
  return(df)
}

# 4. Función de Normalización Manual Vectorizada
normalizacion_manual <- function(M, campo, thesaurus_path, exclusions_path) {
  cat(paste("\nProcesando Campo:", campo, "\n"))
  
  # Leer archivos de reglas
  thesaurus_df <- leer_reglas_csv(thesaurus_path)
  exclusions_df <- leer_reglas_csv(exclusions_path)
  
  # Preparar Diccionario de Sinónimos
  diccionario <- NULL
  if (!is.null(thesaurus_df) && "Synonym" %in% names(thesaurus_df) && "Label" %in% names(thesaurus_df)) {
    
    # Estandarización de Case: Keywords (DE/ID) en minúsculas; Nombres Propios (AU_UN/SO/AU_CO) mantienen case.
    if (campo %in% c("DE", "ID")) {
      thesaurus_df <- thesaurus_df %>% mutate(Synonym = tolower(trimws(Synonym)), Label = tolower(trimws(Label)))
    } else {
      thesaurus_df <- thesaurus_df %>% mutate(Synonym = trimws(Synonym), Label = trimws(Label))
    }
    # Filtrar NAs y vacíos
    thesaurus_df <- filter(thesaurus_df, !is.na(Synonym) & !is.na(Label) & Synonym != "")
    # Crear un vector nombrado para el mapeo rápido (eficiente)
    diccionario <- setNames(thesaurus_df$Label, thesaurus_df$Synonym)
    cat(paste("-> Tesauro cargado:", length(diccionario), "reglas.\n"))
  } else {
    cat("-> Tesauro no encontrado o formato incorrecto (Synonym/Label).\n")
  }
  
  # Preparar Lista de Exclusiones
  lista_exclusion <- NULL
  if (!is.null(exclusions_df) && "Term" %in% names(exclusions_df)) {
    if (campo %in% c("DE", "ID")) {
      lista_exclusion <- tolower(trimws(na.omit(exclusions_df$Term)))
    } else {
      lista_exclusion <- trimws(na.omit(exclusions_df$Term))
    }
    lista_exclusion <- lista_exclusion[lista_exclusion != ""]
    cat(paste("-> Exclusiones cargadas:", length(lista_exclusion), "términos.\n"))
  } else {
    cat("-> Exclusiones no encontradas o formato incorrecto (Term).\n")
  }
  
  # Si no hay reglas, retornar M sin cambios
  if (is.null(diccionario) && is.null(lista_exclusion)) return(M)
  
  # Proceso de Normalización
  vector_datos <- M[[campo]]
  
  # Estandarización de Case en los datos originales (consistente con las reglas)
  if (campo %in% c("DE", "ID")) {
    vector_datos <- tolower(vector_datos)
  }
  
  # Función para procesar cada celda (maneja múltiples términos separados por ";")
  procesar_celda <- function(celda) {
    if (is.na(celda) || celda == "") return(NA_character_)
    
    # Dividir por ";", limpiar espacios
    terminos <- trimws(unlist(strsplit(celda, ";")))
    
    # 1. Aplicar Tesauro (Mapeo Vectorizado)
    if (!is.null(diccionario)) {
      # Usamos match para encontrar eficientemente los términos que necesitan reemplazo
      indices_match <- match(terminos, names(diccionario))
      terminos[!is.na(indices_match)] <- diccionario[indices_match[!is.na(indices_match)]]
    }
    
    # 2. Aplicar Exclusiones (Filtrado)
    if (!is.null(lista_exclusion)) {
      terminos <- terminos[!terminos %in% lista_exclusion]
    }
    
    # 3. Limpieza final: eliminar duplicados dentro de la celda y términos vacíos
    terminos <- unique(terminos[terminos != ""])
    
    # Reconstruir la cadena
    if (length(terminos) == 0) return(NA_character_)
    return(paste(terminos, collapse = ";"))
  }
  
  # Aplicar la función a todo el vector usando sapply
  cat("-> Aplicando reglas (esto puede tomar un momento)...\n")
  # Usamos sapply para aplicar la lógica a cada fila del dataset
  M[[campo]] <- sapply(vector_datos, procesar_celda)
  
  cat("-> Procesamiento completado.\n")
  return(M)
}

# 5. Aplicación de la Normalización

# Aplicamos la función manual definiendo las rutas a los archivos específicos.
# Verifica que los nombres de los archivos CSV coincidan exactamente.

M <- normalizacion_manual(M, "DE", 
                          paste0(ruta_limpieza, "Thesaurus_DE_Final.csv"),
                          paste0(ruta_limpieza, "Exclusions_DE_Final.csv"))

M <- normalizacion_manual(M, "ID", 
                          paste0(ruta_limpieza, "Thesaurus_ID_Final.csv"),
                          paste0(ruta_limpieza, "Exclusions_ID_Final.csv"))

# Nota: Para Affiliations, los nombres de archivo deben ser Thesaurus_Affiliations_Final.csv
M <- normalizacion_manual(M, "AU_UN", 
                          paste0(ruta_limpieza, "Thesaurus_Affiliations_Final.csv"),
                          paste0(ruta_limpieza, "Exclusions_Affiliations_Final.csv"))

# Campos adicionales (si creaste los archivos)
M <- normalizacion_manual(M, "AU_CO", 
                          paste0(ruta_limpieza, "Thesaurus_Country_Final.csv"),
                          paste0(ruta_limpieza, "Exclusions_Country_Final.csv"))

M <- normalizacion_manual(M, "SO", 
                          paste0(ruta_limpieza, "Thesaurus_SO_Final.csv"),
                          paste0(ruta_limpieza, "Exclusions_SO_Final.csv"))

# 6. Guardado del Dataset Master
save(M, file = ruta_datos_master)

print("------------------------------------------------------")
print("¡Limpieza programática (Manual Robusta) completada exitosamente!")
print(paste("Dataset Master guardado en:", ruta_datos_master))
print("------------------------------------------------------")