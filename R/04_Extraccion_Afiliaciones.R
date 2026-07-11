library(bibliometrix)
library(dplyr)
library(tidyr)
library(readr)

# !! Verifica la ruta_base !!
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos <- paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_TEMATICO_FINAL.RData")
ruta_limpieza <- paste0(ruta_base, "05_Thesaurus_Limpieza/")

# Cargar los datos (Dataframe 'M')
load(ruta_datos)
print("Datos cargados. Iniciando extracción de Afiliaciones (Campo AU_UN)...")

# Extracción y preparación del campo AU_UN (Affiliations University)
field <- "AU_UN"

Affiliations <- M %>%
  select(all_of(field)) %>%
  filter(!is.na(.[[field]])) %>%
  # Separar las afiliaciones delimitadas por ";"
  separate_rows(all_of(field), sep = ";") %>%
  # Limpieza: remover espacios. Mantenemos mayúsculas/minúsculas originales ya que son nombres propios.
  mutate(across(all_of(field), ~ trimws(.))) %>%
  filter(.[[field]] != "") %>%
  # Contar frecuencias
  count(Term = .[[field]], sort = TRUE)

# Preparar formato para edición
Thesaurus_Edit <- Affiliations %>%
  rename(Frequency = n) %>%
  mutate(Synonym = Term, Label = Term) %>%
  select(Synonym, Label, Frequency)

# Exportar usando write_csv2 (separado por punto y coma, compatible con tu Excel)
write_csv2(Thesaurus_Edit, paste0(ruta_limpieza, "EDITAR_Thesaurus_Afiliaciones.csv"))
print(paste("Extracción completa. Exportadas", nrow(Thesaurus_Edit), "afiliaciones únicas."))
print("Por favor, edita el archivo EDITAR_Thesaurus_Afiliaciones.csv en Excel.")