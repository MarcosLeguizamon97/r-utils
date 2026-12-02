# 🧰 r-utils: Arquitectura Modular para Análisis Estadístico y Gemini API en R

Repositorio centralizado de herramientas estadísticas reutilizables en **R (4.5.0+)** que integra el cálculo determinista del ecosistema *tidyverse / easystats* con la generación asistida por IA mediante **`ellmer`**, **`btw`** y **`gander`** sobre la API de Google Gemini.

---

## 🎯 Filosofía del Proyecto

1. **Separación de responsabilidades:**
   * **R Determinista ($0 de costo):** Inspección de datos, manejo de `NA`, detección de asimetría, gráficos estadísticos con reglas estéticas fijas y tabulación robusta.
   * **Gemini API (via `ellmer`):** Generación de código a medida, armado de plantillas Quarto (`.qmd`) e interpretación narrativa de resultados.
2. **Optimización de cuota gratuita (Free Tier):** Prioriza modelos con alto límite diario (`gemini-3.5-flash-lite` y `gemini-3.1-flash-lite` con 500 RPD y 250K TPM), comprime metadatos de tablas eliminando geometrías `sf` pesadas y reinicia el historial de turnos (`set_turns()`) al cambiar de eje analítico.
3. **Portabilidad:** Diseñado para cargarse remotamente desde cualquier entorno (RStudio local, computadoras compartidas o Posit Cloud) mediante `source()` sin exponer credenciales.

---

## 📂 Estructura del Repositorio

```text
r-utils/
├── .gitignore                      # Bloquea .Renviron, .RData y archivos temporales de sesión
├── README.md                       # Documentación y guía de uso
├── cargar_todo.R                   # Script maestro: instala/verifica paquetes y carga módulos
└── R/
    ├── 01_gemini_core.R            # Conexión silenciosa con fallback y resumen ligero de datasets
    ├── 02_graficos_estandar.R      # Gráficos ggplot2 deterministas con ajuste automático por asimetría
    ├── 03_diagnostico_limpieza.R   # Diagnóstico de faltantes/outliers y limpieza de multivaluados
    └── 04_generadores_ia.R         # Prompts empaquetados para reportes Quarto (.qmd) y gráficos
