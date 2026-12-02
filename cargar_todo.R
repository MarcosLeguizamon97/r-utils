# ==============================================================================
# CARGADOR MAESTRO - r-utils
# Importa los 4 módulos del repositorio (funciona tanto vía URL de GitHub como local)
# ==============================================================================

cargar_r_utils <- function(
  base_url = "https://raw.githubusercontent.com/MarcosLeguizamon97/r-utils/main/R",
  ruta_local = NULL
) {
  paquetes_base <- c("tidyverse", "ellmer")
  faltantes <- paquetes_base[!(paquetes_base %in% installed.packages()[, "Package"])]
  
  if (length(faltantes) > 0) {
    stop("Instala los paquetes base primero: install.packages(c('", paste(faltantes, collapse = "', '"), "'))")
  }
  
  modulos <- c(
    "01_gemini_core.R",
    "02_graficos_estandar.R",
    "03_diagnostico_limpieza.R",
    "04_generadores_ia.R"
  )
  
  origen <- if (!is.null(ruta_local) && dir.exists(ruta_local)) ruta_local else base_url
  
  for (mod in modulos) {
    ruta_completa <- paste0(sub("/$", "", origen), "/", mod)
    tryCatch(
      source(ruta_completa, encoding = "UTF-8"),
      error = function(e) warning("No se pudo cargar el módulo ", mod, ": ", e$message)
    )
  }
  
  message("Caja de herramientas 'r-utils' cargada desde: ", origen)
}

# Ejecución automática al hacer source(".../cargar_todo.R")
cargar_r_utils()
