# ==============================================================================
# PLANTILLA MAESTRA DE ANÁLISIS EXPLORATORIO E IA
# ==============================================================================

# 1. Cargar caja de herramientas propia desde GitHub
source("https://raw.githubusercontent.com/MarcosLeguizamon97/r-utils/main/cargar_todo.R")

# 2. Cargar datos (reemplazar por tu archivo)
datos <- iris

# 3. Conectar Gemini (con rotación gratuita y sin geometrías pesadas) y activar gander (Ctrl+Alt+G)
chat <- conectar_gemini(datos)
options(gander.chat = chat)

# 4. Diagnóstico determinista rápido ($0 tokens)
diagnosticar_dataset(datos)
naniar::miss_var_summary(datos)
dlookr::diagnose_outlier(datos)

# 5. Visualización estándar (tuya + ggstatsplot)
graficar_distribucion(datos, Sepal.Length)
ggstatsplot::ggbetweenstats(data = datos, x = Species, y = Petal.Length, type = "nonparametric")

# 6. Generar informe Quarto completo y limpiar historial del chat
generar_reporte_qmd(chat, archivo_salida = "informe_exploratorio.qmd", enfoque = "general")
chat$set_turns(list())
