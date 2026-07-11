# -------------------------------------------------------------------
# SCRIPT 07b: EXPORTACIÓN ROBUSTA A VOSVIEWER (Formato RIS)
# -------------------------------------------------------------------
# Objetivo: Exportar DATASET_MASTER.RData a formato RIS para asegurar
# la correcta lectura de palabras clave en VOSviewer (soluciona el problema de parsing de CSV).

# Cargar paquetes necesarios
if (!require("dplyr")) install.packages("dplyr")
library(dplyr)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos_master <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_MASTER.RData")
ruta_exportacion <- paste0(ruta_base, "03_Resultados/VOSviewer/")
dir.create(ruta_exportacion, showWarnings = FALSE, recursive = TRUE)

# El archivo de salida ahora tendrá extensión .ris
archivo_ris_exportado <- paste0(ruta_exportacion, "DATASET_MASTER_for_VOSviewer.ris")

# 2. Cargar los datos MASTER
if (file.exists(ruta_datos_master)) {
  load(ruta_datos_master)
  if (!exists("M")) stop("Error: El archivo RData no contiene el objeto 'M'.")
  print(paste("Dataset MASTER cargado:", nrow(M), "registros."))
} else {
  stop("Error: No se encontró el archivo DATASET_MASTER.RData.")
}

# 3. Construcción manual del archivo RIS
print("Iniciando construcción manual del archivo RIS...")

# Función auxiliar para manejar valores faltantes (NA) de forma segura
get_value <- function(data, field) {
  if (field %in% names(data)) {
    val <- data[[field]]
    # Verifica si el valor no es NA y no está vacío
    if (!is.na(val) && !is.null(val) && val != "") {
      return(as.character(val))
    }
  }
  return(NULL)
}

# Iniciar la construcción del contenido RIS como un vector de caracteres
ris_content <- c()

# Iterar sobre cada registro (artículo) en el dataframe M
for (i in 1:nrow(M)) {
  record <- M[i, ]
  
  # Tipo de documento (TY). Asumimos Journal Article (JOUR).
  ris_content <- c(ris_content, "TY  - JOUR") 
  
  # Título (TI)
  if (!is.null(ti <- get_value(record, "TI"))) {
    ris_content <- c(ris_content, paste0("TI  - ", ti))
  }
  
  # Autores (AU). RIS requiere una etiqueta AU por autor.
  if (!is.null(au <- get_value(record, "AU"))) {
    authors <- unlist(strsplit(au, ";"))
    for (author in authors) {
      ris_content <- c(ris_content, paste0("AU  - ", trimws(author)))
    }
  }
  
  # Año (PY), Revista/Fuente (JO), Abstract (AB), DOI (DO)
  if (!is.null(py <- get_value(record, "PY"))) ris_content <- c(ris_content, paste0("PY  - ", py))
  if (!is.null(so <- get_value(record, "SO"))) ris_content <- c(ris_content, paste0("JO  - ", so))
  if (!is.null(ab <- get_value(record, "AB"))) ris_content <- c(ris_content, paste0("AB  - ", ab))
  if (!is.null(di <- get_value(record, "DI"))) ris_content <- c(ris_content, paste0("DO  - ", di))
  
  # --- PALABRAS CLAVE (KW) - SECCIÓN CRÍTICA ---
  # Combinamos las palabras clave limpias de Autor (DE) e Índice (ID)
  
  keywords_de <- get_value(record, "DE")
  keywords_id <- get_value(record, "ID")
  
  # Combina ambas listas si existen, usando ";" como separador
  all_keywords_str <- paste(c(keywords_de, keywords_id), collapse = ";")
  
  if (all_keywords_str != "") {
    # Separa por ";", limpia espacios y elimina duplicados
    keywords_list <- unique(trimws(unlist(strsplit(all_keywords_str, ";"))))
    
    # Filtra términos vacíos que puedan haber quedado
    keywords_list <- keywords_list[keywords_list != "" & !is.na(keywords_list)]
    
    # Añade cada palabra clave con la etiqueta KW individualmente
    for (kw in keywords_list) {
      ris_content <- c(ris_content, paste0("KW  - ", kw))
    }
  }
  
  # Fin del registro (ER) y línea en blanco para separar
  ris_content <- c(ris_content, "ER  - ", "") 
}

# 4. Exportación a archivo RIS (Codificación UTF-8)
tryCatch({
  # Escribir el contenido al archivo, asegurando UTF-8 (useBytes = TRUE)
  writeLines(ris_content, archivo_ris_exportado, useBytes = TRUE)
  
  print("------------------------------------------------------")
  print("¡Exportación ROBUSTA a formato RIS completada!")
  print(paste("Archivo guardado en:", archivo_ris_exportado))
  print("Ahora VOSviewer debería leer las palabras clave correctamente.")
  print("------------------------------------------------------")
}, error = function(e) {
  print("Error durante la exportación:")
  print(e)
})