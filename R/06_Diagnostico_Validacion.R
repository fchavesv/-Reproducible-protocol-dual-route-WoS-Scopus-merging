# -------------------------------------------------------------------
# SCRIPT DE DIAGNÓSTICO Y VALIDACIÓN DE LA LIMPIEZA
# Compara frecuencias Antes vs. Después mediante Spot Checks
# -------------------------------------------------------------------
library(dplyr)
library(tidyr)
library(knitr) # Para imprimir tablas formateadas limpiamente

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos_brutos <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_TEMATICO_FINAL.RData")
ruta_datos_master <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_MASTER.RData")

# 2. Cargar ambos datasets
cat("Cargando datasets Bruto y Master...\n")
# Cargar el Bruto
load(ruta_datos_brutos)
M_Bruto <- M
# Cargar el Master
load(ruta_datos_master)
M_Master <- M
rm(M) # Eliminar M para evitar confusión

# 3. Función Auxiliar para Calcular Frecuencias
# Esta función debe usar la misma lógica de case sensitivity que el script de limpieza.
calcular_frecuencias <- function(data, campo) {
  # Estandarizar case solo para Keywords (DE/ID)
  if (campo %in% c("DE", "ID")) {
    data <- data %>% mutate(across(all_of(campo), tolower))
  }
  
  data %>%
    select(all_of(campo)) %>%
    filter(!is.na(.[[campo]]) & .[[campo]] != "") %>%
    # Separar filas por ";", limpiar espacios y contar
    separate_rows(all_of(campo), sep = ";") %>%
    mutate(across(all_of(campo), trimws)) %>%
    filter(.[[campo]] != "") %>%
    count(Term = .[[campo]], sort = TRUE)
}

# 4. Función de Comparación (Spot Check)
comparar_frecuencias <- function(M_Bruto, M_Master, campo, terminos_a_chequear) {
  cat(paste("\n\n--- Validación del Campo:", campo, "---\n"))
  
  freq_bruto <- calcular_frecuencias(M_Bruto, campo)
  freq_master <- calcular_frecuencias(M_Master, campo)
  
  # Preparar la comparación para los términos específicos usando full_join
  comp <- freq_bruto %>%
    filter(Term %in% terminos_a_chequear) %>%
    rename(Frec_Bruto = n) %>%
    full_join(filter(freq_master, Term %in% terminos_a_chequear), by = "Term") %>%
    rename(Frec_Master = n) %>%
    # Reemplazar NA por 0 usando coalesce (más limpio que ifelse)
    mutate(Frec_Bruto = coalesce(Frec_Bruto, 0),
           Frec_Master = coalesce(Frec_Master, 0)) %>%
    # Calcular la diferencia
    mutate(Diferencia = Frec_Master - Frec_Bruto) %>%
    # Ordenar por la frecuencia total para ver los más importantes primero
    arrange(desc(Frec_Master + Frec_Bruto))
  
  # Imprimir la tabla formateada usando kable
  print(kable(comp, format = "simple"))
}

# 5. Ejecución de Validaciones (Spot Checks)

# 5.1. Validación de Keywords (DE)
# Chequeamos fusión (adsorption/sorption), plurales (heavy metals), abreviaturas (cr) y exclusiones (article/ph)
terminos_DE <- c("adsorption", "sorption", "heavy metal", "heavy metals", "chromium", "cr", "article", "ph")
comparar_frecuencias(M_Bruto, M_Master, "DE", terminos_DE)

# 5.2. Validación de Keywords (ID)
# Chequeamos fusión de guiones (heavy-metals) y exclusiones clave (aqueous-solution, removal)
terminos_ID <- c("heavy metal", "heavy-metals", "aqueous-solution", "aqueous-solutions", "removal")
comparar_frecuencias(M_Bruto, M_Master, "ID", terminos_ID)


# 5.3. Validación de Afiliaciones (AU_UN)
# Chequeamos la consolidación de instituciones clave y la exclusión de artefactos.
# Nota: Usamos los nombres exactos definidos en el Thesaurus (sensible a mayúsculas/minúsculas).
terminos_AU_UN <- c("CENTRAL SOUTH UNIVERSITY", "CENT SOUTH UNIV", "CENT S UNIV", 
                    "CHINESE ACADEMY OF SCIENCES", "CHINESE ACAD SCI", "A (CORRESPONDING AUTHOR)")
comparar_frecuencias(M_Bruto, M_Master, "AU_UN", terminos_AU_UN)

cat("\n\n--- Validación Finalizada ---\n")