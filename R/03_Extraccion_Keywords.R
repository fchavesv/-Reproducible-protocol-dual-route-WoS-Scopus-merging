library(bibliometrix)
library(dplyr)
library(tidyr)
library(readr)

# !! IMPORTANTE: Verifica que esta ruta_base es correcta !!
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_TEMATICO_FINAL.RData")
ruta_limpieza <- paste0(ruta_base, "05_Thesaurus_Limpieza/")

# Cargar los datos fusionados (Se carga el dataframe llamado 'M')
load(ruta_datos)
print("Datos cargados. Iniciando extracción...")

# Función para extraer y preparar la plantilla del tesauro
prepare_thesaurus_template <- function(data, field, output_filename) {
  print(paste("Procesando campo:", field))
  
  # Extracción, separación y limpieza básica
  Keywords <- data %>%
    select(all_of(field)) %>%
    filter(!is.na(.[[field]])) %>%
    # Separar las palabras clave delimitadas por ";"
    separate_rows(all_of(field), sep = ";") %>%
    # Limpieza: remover espacios y asegurar minúsculas
    mutate(across(all_of(field), ~ trimws(tolower(.)))) %>%
    filter(.[[field]] != "") %>%
    # Contar frecuencias
    count(Term = .[[field]], sort = TRUE)
  
  # Preparar formato para edición: Synonym, Label, Frequency
  # 'Synonym' es el término original. 'Label' es el estandarizado (inicialmente igual a Synonym).
  Thesaurus_Edit <- Keywords %>%
    rename(Frequency = n) %>%
    mutate(Synonym = Term, Label = Term) %>%
    select(Synonym, Label, Frequency) # Asegurar el orden correcto
  
  # Exportar a CSV
  write_csv(Thesaurus_Edit, paste0(ruta_limpieza, output_filename))
  print(paste("Exportados", nrow(Thesaurus_Edit), "términos únicos."))
}

# Ejecutar para DE (Author Keywords) y ID (Index Keywords)
prepare_thesaurus_template(M, "DE", "EDITAR_Thesaurus_DE.csv")
prepare_thesaurus_template(M, "ID", "EDITAR_Thesaurus_ID.csv")

print("Extracción completa. Edita los archivos CSV en la carpeta 05_Thesaurus_Limpieza.")