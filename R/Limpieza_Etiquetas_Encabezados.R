# -------------------------------------------------------------------
# SCRIPT 20L: Análisis Historiográfico - CONSTRUCCIÓN MANUAL DEL GRÁFICO
# -------------------------------------------------------------------
# Objetivo: Construir manualmente el objeto de red 'igraph' a partir
# de los resultados de histNetwork para bypassar el error de histPlot.

# Cargar paquetes necesarios
if (!require("bibliometrix")) install.packages("bibliometrix")
if (!require("stringr")) install.packages("stringr")
if (!require("tools")) install.packages("tools")
if (!require("igraph")) install.packages("igraph")

library(bibliometrix)
library(stringr)
library(tools)
library(igraph)

# 1. Configuración de Rutas
ruta_base <- "C:/Tesis_Bibliometria/"
ruta_datos_procesados <- paste0(ruta_base, "02_Datos_Procesados/Estructurales/")
ruta_resultados <- paste0(ruta_base, "03_Resultados/Fase8_Historiograph/")
if (!dir.exists(ruta_resultados)) dir.create(ruta_resultados)

# 2. Cargar y Preparar los Datos
env_temp <- new.env()
load(paste0(ruta_datos_procesados, "WOS_Estructural.RData"), envir = env_temp)
M_data <- get(ls(env_temp)[1], envir = env_temp)
rm(env_temp)
print("Objeto de datos cargado y asignado de forma segura.")

# 3. Calcular la Red Historiográfica (Esto funciona)
histResults <- histNetwork(M_data, n = 30, sep = ";")
print("Cálculo de la red historiográfica completado.")

# 4. CONSTRUCCIÓN MANUAL DEL OBJETO IGRAPH (¡LA SOLUCIÓN!)
# Extraemos la matriz de adyacencia (las conexiones)
net_matrix <- histResults$NetMatrix
# Extraemos los datos de los nodos (los documentos)
nodes_data <- histResults$histData

# Creamos el objeto de red 'igraph' a partir de la matriz
g <- graph_from_adjacency_matrix(net_matrix, mode = "directed")
print("Objeto de red 'igraph' construido manualmente.")

# 5. Añadir y Corregir Atributos del Gráfico
# Corregimos las etiquetas y las asignamos
V(g)$name <- tools::toTitleCase(tolower(nodes_data$SR_full))
# Asignamos el tamaño de los nodos basado en las citas locales (LCS)
V(g)$size <- nodes_data$LCS
print("Etiquetas y tamaños de nodos asignados y corregidos.")

# 6. Guardar el Objeto de Red Limpio
save(g, file = paste0(ruta_resultados, "Historiograph_igraph_object.RData"))
print("Objeto de red limpio guardado. Procediendo a graficar.")

# --- INICIO DEL ENTORNO DE GRÁFICO AISLADO ---

# 7. Detachar bibliometrix para evitar conflictos
detach("package:bibliometrix", unload = TRUE)
print("Paquete 'bibliometrix' detachado para entorno de gráfico limpio.")

# 8. Cargar solo el objeto de red limpio
load(paste0(ruta_resultados, "Historiograph_igraph_object.RData"))

# 9. Visualización Final y Profesional
png(paste0(ruta_resultados, "Historiograph_Top30_FINAL.png"), width = 3000, height = 2200, res = 300)

plot(g,
     layout = layout_with_fr(g),
     vertex.label = V(g)$name,
     vertex.size = V(g)$size * 0.3, # Ajustamos la escala del tamaño
     vertex.color = "#2c7fb8",
     vertex.label.color = "black",
     vertex.label.cex = 0.8,
     edge.arrow.size = 0.4,
     edge.color = "gray70"
)

title("Red Historiográfica (Top 30 Documentos más Citados)", cex.main = 1.5)
dev.off()

print("------------------------------------------------------")
print("¡ANÁLISIS BIBLIOMÉTRICO COMPLETADO EXITOSAMENTE!")
print(paste("La imagen definitiva se guardó como Historiograph_Top30_FINAL.png en:", ruta_resultados))
print("------------------------------------------------------")