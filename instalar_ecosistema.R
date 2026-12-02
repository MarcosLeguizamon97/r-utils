# ==============================================================================
# INSTALADOR DEL ECOSISTEMA ESTADÍSTICO E IA (Ejecutar 1 vez por entorno)
# ==============================================================================

paquetes_ecosistema <- c(
  # Núcleo y manipulación
  "tidyverse", "sf", "scales",
  # Asistentes IA en R
  "ellmer", "btw", "gander",
  # Diagnóstico y calidad de datos
  "naniar", "dlookr", "summarytools", "pointblank",
  # Gráficos estadísticos y reportes interactivos
  "ggstatsplot", "modelsummary", "DT", "plotly"
)

faltantes <- paquetes_ecosistema[!(paquetes_ecosistema %in% installed.packages()[, "Package"])]

if (length(faltantes) > 0) {
  message("Instalando ", length(faltantes), " paquetes faltantes: ", paste(faltantes, collapse = ", "))
  install.packages(faltantes)
} else {
  message("Todos los paquetes del ecosistema ya están instalados.")
}
