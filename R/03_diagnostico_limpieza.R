# ==============================================================================
# CAPA 3: DIAGNÓSTICO ESTRUCTURAL Y LIMPIEZA DE DATOS (DETERMINISTA)
# ==============================================================================

library(dplyr)
library(tidyr)
library(stringr)

#' Diagnóstico rápido de calidad de datos (faltantes, tipos y cardinalidad)
diagnosticar_dataset <- function(df) {
  df_plano <- if (inherits(df, "sf") && requireNamespace("sf", quietly = TRUE)) {
    sf::st_drop_geometry(df)
  } else {
    as.data.frame(df)
  }
  
  tibble::tibble(
    variable = names(df_plano),
    tipo = vapply(df_plano, function(x) class(x)[1], character(1)),
    n_total = nrow(df_plano),
    n_na = vapply(df_plano, function(x) sum(is.na(x)), integer(1)),
    pct_na = round(n_na / n_total * 100, 1),
    valores_unicos = vapply(df_plano, function(x) length(unique(x[!is.na(x)])), integer(1))
  ) |>
    dplyr::arrange(desc(pct_na))
}

#' Resumen robusto por grupo (mediana, IQR, media, DE y conteo de válidos)
resumir_por_grupo <- function(df, var_grupo, var_numerica) {
  df |>
    dplyr::filter(!is.na({{ var_numerica }})) |>
    dplyr::group_by({{ var_grupo }}) |>
    dplyr::summarise(
      n = dplyr::n(),
      mediana = median({{ var_numerica }}, na.rm = TRUE),
      iqr = IQR({{ var_numerica }}, na.rm = TRUE),
      q25 = quantile({{ var_numerica }}, 0.25, na.rm = TRUE),
      q75 = quantile({{ var_numerica }}, 0.75, na.rm = TRUE),
      media = mean({{ var_numerica }}, na.rm = TRUE),
      de = sd({{ var_numerica }}, na.rm = TRUE),
      .groups = "drop"
    ) |>
    dplyr::arrange(desc(mediana))
}

#' Desdobla columnas multivaluadas separadas por delimitador (ej. "13.2 | 33 | 132")
separar_multivaluados <- function(df, columna, separador = "\\|") {
  df |>
    dplyr::mutate(dplyr::across({{ columna }}, as.character)) |>
    tidyr::separate_longer_delim({{ columna }}, delim = stringr::regex(separador)) |>
    dplyr::mutate(dplyr::across({{ columna }}, stringr::str_squish))
}
