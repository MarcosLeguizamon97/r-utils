# ==============================================================================
# CAPA 1: CONEXIÓN Y OPTIMIZACIÓN DE CONTEXTO (GEMINI API VIA ELLMER)
# ==============================================================================

library(ellmer)

#' Extrae metadatos y resumen estadístico compacto sin enviar geometrías ni textos pesados
resumir_df <- function(df, nombre_df = deparse(substitute(df)), max_cols = 50) {
  if (!is.data.frame(df)) stop("El objeto debe ser un data.frame, tibble o sf.")
  
  if (inherits(df, "sf") && requireNamespace("sf", quietly = TRUE)) {
    df_ligero <- sf::st_drop_geometry(df)
  } else {
    df_ligero <- as.data.frame(df)
  }
  
  # Filtrar columnas tipo lista, geometrías sueltas o cadenas extensas (> 200 caracteres)
  es_pesada <- vapply(df_ligero, function(col) {
    is.list(col) ||
      inherits(col, "sfc") ||
      (is.character(col) && any(nchar(col) > 200, na.rm = TRUE))
  }, logical(1))
  
  cols_omitidas <- names(df_ligero)[es_pesada]
  df_ligero <- df_ligero[, !es_pesada, drop = FALSE]
  
  aviso_cols <- ""
  if (ncol(df_ligero) > max_cols) {
    aviso_cols <- paste0("\n(Nota: se muestran las primeras ", max_cols, " de ", ncol(df_ligero), " columnas)")
    df_ligero <- df_ligero[, seq_len(max_cols), drop = FALSE]
  }
  
  estructura <- capture.output(str(df_ligero, vec.len = 2, give.attr = FALSE))
  resumen <- capture.output(summary(df_ligero))
  
  info_omitidas <- if (length(cols_omitidas) > 0) {
    paste0("\nColumnas pesadas omitidas (", length(cols_omitidas), "): ", paste(cols_omitidas, collapse = ", "))
  } else {
    ""
  }
  
  paste0(
    "Dataset: ", nombre_df, " (", nrow(df), " filas, ", ncol(df), " cols totales)",
    info_omitidas,
    aviso_cols, "\n\n",
    "--- ESTRUCTURA ---\n", paste(estructura, collapse = "\n"), "\n\n",
    "--- SUMMARY ---\n", paste(resumen, collapse = "\n")
  )
}

#' Conecta en silencio priorizando modelos gratuitos de alta cuota (500 RPD / 250K TPM)
conectar_gemini <- function(
  df_contexto = NULL,
  nombre_df = deparse(substitute(df_contexto)),
  modelos = c("gemini-3.5-flash-lite", "gemini-3.1-flash-lite", "gemma-4-31b-it", "gemma-4-26b-a4b-it")
) {
  if (Sys.getenv("GEMINI_API_KEY") == "") {
    stop("GEMINI_API_KEY no encontrada. Configúrala en ~/.Renviron y reinicia R.")
  }
  
  contexto_datos <- if (!is.null(df_contexto)) {
    paste0("\nContexto del dataset activo:\n", resumir_df(df_contexto, nombre_df))
  } else {
    ""
  }
  
  instrucciones <- paste0(
    "Eres un estadístico senior experto en R (tidyverse, ggplot2, sf, Quarto).\n",
    "Reglas estrictas:\n",
    "1. Entrega SOLO código R (o código fuente .qmd si se solicita un reporte), reproducible y comentado, sin saludos ni despedidas.\n",
    "2. Usa pipe nativo (|>) y manejo explícito de valores faltantes (NA).\n",
    "3. En variables asimétricas, prioriza medianas, rangos intercuartílicos (IQR) y cuantiles frente a promedios simples.",
    contexto_datos
  )
  
  for (m in modelos) {
    chat <- chat_google_gemini(model = m, system_prompt = instrucciones)
    prueba <- try(chat$chat("Responde solo: OK", echo = "none"), silent = TRUE)
    if (!inherits(prueba, "try-error")) {
      chat$set_turns(list()) # Reinicia memoria a 0 tokens acumulados
      message("Conectado exitosamente a: ", m)
      return(chat)
    }
  }
  stop("Todos los modelos están saturados en este momento. Intenta en unos minutos.")
}
