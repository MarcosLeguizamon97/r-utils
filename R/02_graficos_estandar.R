# ==============================================================================
# CAPA 2: HERRAMIENTAS GRÁFICAS DETERMINISTAS EN GGPLOT2 (SIN GASTO DE TOKENS)
# ==============================================================================

library(ggplot2)
library(dplyr)

#' Tema editorial estandarizado para reportes
tema_editorial <- function(base_size = 11) {
  theme_minimal(base_size = base_size, base_family = "sans") +
    theme(
      plot.title = element_text(face = "bold", size = base_size + 2, color = "#0F172A"),
      plot.subtitle = element_text(size = base_size - 1, color = "#475569", margin = margin(b = 10)),
      plot.caption = element_text(size = base_size - 2, color = "#64748B", hjust = 0),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E2E8F0", linewidth = 0.4),
      axis.title = element_text(face = "bold", size = base_size, color = "#334155"),
      legend.position = "bottom"
    )
}

#' Histograma automático con detección de asimetría, escala log10 opcional y métricas en subtítulo
graficar_distribucion <- function(df, variable, umbral_asimetria = 1.0, bins = 30) {
  var_expr <- rlang::enquo(variable)
  nombre_var <- rlang::as_name(var_expr)
  
  vec_total <- dplyr::pull(df, !!var_expr)
  vec_valido <- vec_total[!is.na(vec_total)]
  
  n_valido <- length(vec_valido)
  n_na <- sum(is.na(vec_total))
  
  # Cálculo de asimetría muestral (sin requerir paquetes extra)
  m <- mean(vec_valido)
  s <- sd(vec_valido)
  asimetria <- if (s > 0) mean(((vec_valido - m) / s)^3) else 0
  
  usar_log <- (abs(asimetria) > umbral_asimetria) && all(vec_valido > 0)
  
  p <- ggplot(df |> dplyr::filter(!is.na(!!var_expr)), aes(x = !!var_expr)) +
    tema_editorial()
  
  if (usar_log) {
    mediana <- median(vec_valido)
    q25 <- quantile(vec_valido, 0.25)
    q75 <- quantile(vec_valido, 0.75)
    
    p <- p +
      geom_histogram(bins = bins, fill = "#2563EB", color = "white", alpha = 0.85) +
      scale_x_log10(labels = scales::comma) +
      geom_vline(xintercept = mediana, color = "#DC2626", linewidth = 0.9) +
      geom_vline(xintercept = c(q25, q75), color = "#DC2626", linewidth = 0.5, linetype = "dashed") +
      labs(
        title = paste("Distribución de", nombre_var, "(Escala Log10 por asimetría)"),
        subtitle = sprintf("n = %d | NA = %d | Mediana = %.2f [IQR: %.2f - %.2f] | Asimetría = %.2f",
                           n_valido, n_na, mediana, q25, q75, asimetria),
        x = paste(nombre_var, "(escala log10)"),
        y = "Frecuencia",
        caption = "Línea sólida roja: Mediana | Líneas punteadas: Cuartiles Q1 y Q3"
      )
  } else {
    p <- p +
      geom_histogram(bins = bins, fill = "#0284C7", color = "white", alpha = 0.85) +
      geom_vline(xintercept = m, color = "#059669", linewidth = 0.9) +
      geom_vline(xintercept = c(m - s, m + s), color = "#059669", linewidth = 0.5, linetype = "dashed") +
      labs(
        title = paste("Distribución de", nombre_var),
        subtitle = sprintf("n = %d | NA = %d | Media = %.2f (DE = %.2f) | Asimetría = %.2f",
                           n_valido, n_na, m, s, asimetria),
        x = nombre_var,
        y = "Frecuencia",
        caption = "Línea sólida verde: Media | Líneas punteadas: ±1 Desviación Estándar"
      )
  }
  
  return(p)
}
