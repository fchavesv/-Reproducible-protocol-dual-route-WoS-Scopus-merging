# -------------------------------------------------------------------
# SCRIPT 14 (v8 PAJEK FORMAT - COMPLETO): Exportación a Formato Pajek (.net)
# -------------------------------------------------------------------
# Objetivo: Generar redes de colaboración (Países T10, Instituciones T15 y T30) 
# en formato Pajek para VOSviewer, garantizando integridad de datos.

# Cargar paquetes necesarios
if (!require("bibliometrix")) install.packages("bibliometrix")
if (!require("dplyr")) install.packages("dplyr")
if (!require("igraph")) install.packages("igraph")
if (!require("stringr")) install.packages("stringr")
library(bibliometrix)
library(dplyr)
library(igraph)
library(stringr)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos_entrada <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_ANALISIS_FINAL.RData")
ruta_salida <- paste0(ruta_base, "03_Resultados/")

# 2. Cargar los datos
if (!file.exists(ruta_datos_entrada)) {
  stop("ERROR: No se encontró DATASET_ANALISIS_FINAL.RData.")
} else {
  load(ruta_datos_entrada)
}
print("Dataset ANALISIS_FINAL cargado. Iniciando generación de redes en R (v8 Pajek)...")

# 3. Función de Sanitización Integral (Adaptada para Pajek)
sanitizar_integral_pajek <- function(vector_datos) {
  sani <- iconv(vector_datos, to = "UTF-8", sub = "")
  sani <- gsub("[^[:print:]]", "", sani) # No-imprimibles
  sani <- gsub("\t|[\r\n]", " ", sani)   # Format-breakers
  # FIX PAJEK CRUCIAL: Reemplazar comillas dobles (") por simples (').
  sani <- gsub('"', "'", sani) 
  sani <- gsub(" +", " ", sani)
  sani <- trimws(sani)
  return(sani)
}

# Aplicar Sanitización al Dataset M
print("-> Aplicando sanitización integral (Pajek compatible)...")
M$AU_UN <- sanitizar_integral_pajek(M$AU_UN)
M$AU_CO <- sanitizar_integral_pajek(M$AU_CO)
print("-> Sanitización completada.")

# 4. Función Maestra de Exportación a PAJEK (.net)
exportar_pajek_nativo <- function(M, network_type, output_prefix, min_docs = 5) {
  
  cat(paste("\n--- Procesando red:", network_type, "(Umbral >=", min_docs, "docs) ---\n"))
  
  # A-C. Preparación de Datos (Lógica Nuclear mantenida)
  field_tag <- ifelse(network_type == "countries", "AU_CO", "AU_UN")
  terminos_vector <- M[[field_tag]] %>% str_split(";") %>% unlist() %>% trimws()
  productividad <- data.frame(Label = terminos_vector) %>% filter(Label != "" & !is.na(Label)) %>% count(Label, name = "Documents")
  
  cat("-> Calculando matriz de red (Full Dataset)...\n")
  net_matrix <- biblioNetwork(M, analysis = "collaboration", network = network_type, sep = ";")
  
  # D. Integración y Filtrado
  nodos_en_matriz <- rownames(net_matrix)
  nodos_alineados <- productividad %>% filter(Label %in% nodos_en_matriz)
  nodos_finales_preliminar <- nodos_alineados %>% filter(Documents >= min_docs)
  
  if (nrow(nodos_finales_preliminar) == 0) {
    cat("-> No hay nodos que superen el umbral.\n")
    return()
  }
  
  etiquetas_validas <- intersect(nodos_finales_preliminar$Label, rownames(net_matrix))
  net_matrix_filtered <- net_matrix[etiquetas_validas, etiquetas_validas, drop = FALSE]
  nodos_finales <- nodos_finales_preliminar %>% filter(Label %in% etiquetas_validas)
  cat(paste("-> Nodos que superan el umbral:", nrow(nodos_finales), "\n"))
  
  # E. Preparación de Vértices (Nodos)
  vertices <- nodos_finales %>%
    arrange(desc(Documents)) %>%
    mutate(id = row_number()) %>%
    select(id, label = Label, weight = Documents)
  
  # F. Preparación de Aristas (Conexiones)
  if (nrow(net_matrix_filtered) < 2) {
    aristas <- data.frame(Source=integer(), Target=integer(), Weight=numeric())
  } else {
    g <- graph_from_adjacency_matrix(net_matrix_filtered, mode = "undirected", weighted = TRUE, diag = FALSE)
    label_to_id_numeric <- setNames(vertices$id, vertices$label)
    network_file_raw <- igraph::as_data_frame(g, what="edges")
    
    aristas <- network_file_raw %>%
      filter(from %in% names(label_to_id_numeric) & to %in% names(label_to_id_numeric)) %>%
      mutate(Source = label_to_id_numeric[from],
             Target = label_to_id_numeric[to]) %>%
      select(Source, Target, Weight = weight)
  }
  
  # G. Construcción Manual del Archivo Pajek (.net)
  pajek_path <- paste0(output_prefix, ".net")
  pajek_content <- c()
  
  # 1. Sección *Vertices
  pajek_content <- c(pajek_content, paste("*Vertices", nrow(vertices)))
  # Formato: ID "Label" Weight (Usamos sprintf para formateo robusto)
  vertices_lines <- sprintf('%d "%s" %f', vertices$id, vertices$label, vertices$weight)
  pajek_content <- c(pajek_content, vertices_lines)
  
  # 2. Sección *Edges
  if (nrow(aristas) > 0) {
    pajek_content <- c(pajek_content, "*Edges")
    # Formato: Source Target Weight
    aristas_lines <- sprintf('%d %d %f', aristas$Source, aristas$Target, aristas$Weight)
    pajek_content <- c(pajek_content, aristas_lines)
  }
  
  # 3. Exportación (Control absoluto con base::writeLines y UTF-8)
  con <- file(pajek_path, open="w", encoding="UTF-8")
  writeLines(pajek_content, con)
  close(con)
  
  cat(paste("-> Archivo Pajek (.net) generado (UTF-8):", pajek_path, "\n"))
}

# 5. Ejecución (Generación de las 3 Redes)

# Red de Países (T=10)
exportar_pajek_nativo(M, "countries", paste0(ruta_salida, "VOS_PAJEK_Paises_T10"), min_docs = 10)

# Red de Instituciones (T=15 - Completa)
exportar_pajek_nativo(M, "universities", paste0(ruta_salida, "VOS_PAJEK_Instituciones_T15"), min_docs = 15)

# Red de Instituciones (T=30 - Enfocada en la Élite)
exportar_pajek_nativo(M, "universities", paste0(ruta_salida, "VOS_PAJEK_Instituciones_T30"), min_docs = 30)


print("------------------------------------------------------")
print("¡Generación de archivos Pajek (.net) completada!")
print("Carga los archivos .net en VOSviewer usando la pestaña 'Pajek'.")
print("------------------------------------------------------")