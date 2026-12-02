# ==============================================================================
# CAPA 4: GENERADORES ASISTIDOS POR IA (PROMPTS EMPAQUETADOS)
# ==============================================================================

#' Genera un documento Quarto (.qmd) completo listo para renderizar a HTML interactivo
generar_reporte_qmd <- function(
  chat,
  archivo_salida = "reporte_exploratorio.qmd",
  enfoque = "general",
  titulo = "Informe de Análisis Exploratorio"
) {
  prompt_reporte <- paste0(
    "Genera el código fuente completo de un documento Quarto (.qmd) válido listo para renderizar a HTML.\n",
    "Requisitos obligatorios:\n",
    "1. Encabezado YAML limpio de Quarto (NO mezclar sintaxis de RMarkdown 'output:'):\n",
    "   ---\n",
    "   title: \"", titulo, "\"\n",
    "   date: today\n",
    "   format:\n",
    "     html:\n",
    "       toc: true\n",
    "       toc-location: left\n",
    "       theme: flatly\n",
    "       embed-resources: true\n",
    "   execute:\n",
    "     echo: false\n",
    "     warning: false\n",
    "     message: false\n",
    "   ---\n",
    "2. Enfoque del análisis: ", enfoque, ".\n",
    "3. Estructura del informe:\n",
    "   - Resumen Ejecutivo con los principales hallazgos.\n",
    "   - Diagnóstico de calidad de datos (valores faltantes NA, tipos y detección de outliers).\n",
    "   - Tabla resumen interactiva con DT::datatable() mostrando estadísticos robustos (mediana, IQR, media, DE).\n",
    "   - Al menos 2 gráficos interactivos construidos con ggplot2 + plotly::ggplotly() con paletas accesibles.\n",
    "   - Interpretación estadística breve y rigurosa debajo de cada tabla y gráfico.\n",
    "4. NO incluyas llamadas a 'ellmer' ni 'chat_google_gemini' dentro del documento .qmd.\n",
    "5. Entrega únicamente el texto puro del archivo .qmd, sin bloques de explicación externos."
  )
  
  respuesta <- chat$chat(prompt_reporte, echo = "none")
  respuesta_limpia <- gsub("^```[a-zA-Z]*\\n|\\n```$", "", trimws(respuesta))
  
  writeLines(respuesta_limpia, archivo_salida, useBytes = TRUE)
  chat$set_turns(list()) # Reiniciar memoria para ahorrar tokens
  message("Informe Quarto guardado exitosamente en: ", archivo_salida)
}

#' Solicita un gráfico ggplot2 a medida aplicando las reglas estéticas del repositorio
pedir_codigo_ggplot <- function(chat, descripcion_grafico, nombre_df = "datos") {
  prompt_grafico <- paste0(
    "Escribe únicamente el código R (sin bloques de texto explicativo) para crear el siguiente gráfico con ggplot2 ",
    "sobre el dataframe `", nombre_df, "`:\n",
    "Requerimiento: ", descripcion_grafico, "\n\n",
    "Reglas obligatorias:\n",
    "1. Usa pipe nativo (|>) y filtra explícitamente los NA relevantes.\n",
    "2. Aplica theme_minimal() con títulos en negrita y subtítulo informativo.\n",
    "3. Usa una paleta accesible (viridis o tonos azul/verde sobrios).\n",
    "4. Si hay asimetría, prioriza medianas y rangos intercuartílicos."
  )
  
  respuesta <- chat$chat(prompt_grafico, echo = "none")
  respuesta_limpia <- gsub("^```[a-zA-Z]*\\n|\\n```$", "", trimws(respuesta))
  return(respuesta_limpia)
}
