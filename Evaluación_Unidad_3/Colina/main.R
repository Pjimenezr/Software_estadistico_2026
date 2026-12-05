# main.R  -  Script principal

# 0. Paquetes y funciones
paquetes <- c("dplyr", "purrr", "stringr", "tibble", "data.table",
              "microbenchmark", "rmarkdown", "knitr")
faltan <- paquetes[!paquetes %in% rownames(installed.packages())]
if (length(faltan) > 0) install.packages(faltan)

suppressPackageStartupMessages({
  library(dplyr); library(purrr); library(stringr)
  library(tibble); library(data.table); library(microbenchmark); library(knitr)
})

source("functions.R")
options(timeout = 1800)
dir.create("data", showWarnings = FALSE)
dir.create("outputs", showWarnings = FALSE)

# URLs entregadas
urls <- c("https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2022/esi_2022.csv?sfvrsn=9c939ccc_4&download=true",
"https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2021/esi_2021.csv?sfvrsn=bead03fb_4&download=true",
"https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020-personas.csv?sfvrsn=66c7160_4&download=true",
"https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true",
"https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true"
)

# EJERCICIO 1: descarga
# 1.1 Nombres de los archivos
nombres_archivos <- map_chr(urls, extraer_nombre)
nombres_archivos

# 1.3 Descarga masiva: cada URL se une con su nombre de archivo
# (descargar_base() estandariza la URL si la original falla, ej: la de 2020)
rutas <- map2_chr(urls, nombres_archivos, descargar_base, carpeta = "data")
list.files("data")

# EJERCICIO 2: lectura
archivos <- list.files("data", pattern = "\\.csv$", full.names = TRUE)
anios <- str_extract(basename(archivos), "\\d{4}")        # versión = año

lista_esi <- archivos %>% map(leer_base) %>% set_names(anios)
lista_esi <- lista_esi[sort(names(lista_esi))]            # ordenar 2018 -> 2022

verificar_variables(lista_esi)
map(lista_esi, dim)

# EJERCICIO 3: indicadores
tabla1 <- tabla_personas_hogares(lista_esi)
tabla1

tabla2 <- tabla_ingresos(lista_esi)
tabla2

# EJERCICIO 4: eficiencia
# Para las estrategias con data.table se convierte la lista una sola vez
lista_dt <- map(lista_esi, as.data.table)

res_purrr         <- resumen_purrr(lista_esi)
res_dplyr_apilado <- resumen_dplyr_apilado(lista_esi)
res_dt_lista      <- resumen_dt_lista(lista_dt)
res_dt_apilado    <- resumen_dt_apilado(lista_dt)

res_purrr   # resultado de referencia

# ¿Las cuatro estrategias dan lo mismo?
equivalentes <- c(
  dplyr_apilado = isTRUE(all.equal(ordenar_resultado(res_purrr), ordenar_resultado(res_dplyr_apilado))),
  dt_lista      = isTRUE(all.equal(ordenar_resultado(res_purrr), ordenar_resultado(res_dt_lista))),
  dt_apilado    = isTRUE(all.equal(ordenar_resultado(res_purrr), ordenar_resultado(res_dt_apilado)))
)
equivalentes

# Comparación de tiempos (10 repeticiones por estrategia)
mb <- microbenchmark(
  purrr         = resumen_purrr(lista_esi),
  dplyr_apilado = resumen_dplyr_apilado(lista_esi),
  dt_lista      = resumen_dt_lista(lista_dt),
  dt_apilado    = resumen_dt_apilado(lista_dt),
  times = 10
)
tabla_mb <- as_tibble(summary(mb, unit = "ms"))
tabla_mb

# INFORME en outputs/
rmarkdown::render("informe.Rmd", output_dir = "outputs", envir = globalenv())
