# --- 3. Fusión y Deduplicación Rigurosa ---

# 3.1 Fusión Inicial
# Usamos remove.duplicated = FALSE para controlar la deduplicación nosotros mismos.
M_Fusionado_Bruto <- mergeDbSources(M_WOS_Tematico, M_SCOPUS_Tematico, remove.duplicated = FALSE)

# Reporte Inicial (Importante para tu diagrama PRISMA)
n_wos <- nrow(M_WOS_Tematico)
n_scopus <- nrow(M_SCOPUS_Tematico)
n_bruto <- nrow(M_Fusionado_Bruto)
print(paste("Registros WoS:", n_wos, "| Registros Scopus:", n_scopus, "| Total Bruto:", n_bruto))

# 3.2 Preparación para Deduplicación: Estandarización de Campos Clave
M_Fusionado_Bruto <- M_Fusionado_Bruto %>%
  mutate(
    # Limpiar DOI: minúsculas, sin espacios
    DI_clean = tolower(trimws(DI)),
    # Limpiar Título: minúsculas, sin espacios, remover caracteres especiales (puntuación)
    TI_clean = tolower(trimws(gsub("[^a-zA-Z0-9 ]", "", TI)))
  )

# 3.3 Deduplicación en Cascada

# Paso A: Deduplicación por DOI (El método más fiable)
# Mantenemos el primer registro y eliminamos los duplicados si el DOI existe y no está vacío.
M_PasoA <- M_Fusionado_Bruto %>%
  filter(!(duplicated(DI_clean) & !is.na(DI_clean) & DI_clean != ""))

n_pasoA <- nrow(M_PasoA)
print(paste("Después de deduplicación por DOI:", n_pasoA, "| Eliminados:", n_bruto - n_pasoA))

# Paso B: Deduplicación por Título Limpio (Para registros sin DOI fiable)
M_PasoB <- M_PasoA %>%
  filter(!duplicated(TI_clean))

n_pasoB <- nrow(M_PasoB)
print(paste("Después de deduplicación por Título:", n_pasoB, "| Eliminados:", n_pasoA - n_pasoB))

# 3.4 Limpieza Final y Guardado
M_Fusionado_Limpio <- M_PasoB %>%
  select(-DI_clean, -TI_clean) # Eliminar columnas auxiliares

# Estandarización básica de Keywords (minúsculas)
M_Fusionado_Limpio$DE <- tolower(M_Fusionado_Limpio$DE) # Author Keywords
M_Fusionado_Limpio$ID <- tolower(M_Fusionado_Limpio$ID) # Index Keywords

# Guardar el Dataset Final (Renombrar a 'M' para compatibilidad con Biblioshiny)
M <- M_Fusionado_Limpio
save(M, file = paste0(ruta_base, "02_Datos_Procesados/Fusionado_Tematico/DATASET_TEMATICO_FINAL.RData"))

print("Fase 3 completada: Fusión y deduplicación finalizadas.")
print(paste("Total de registros únicos:", nrow(M)))