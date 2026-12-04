# Evaluación Final - Manejo de Software Estadístico
# Encuesta Suplementaria de Ingresos 2018-2022

# Paquetes necesarios
library(stringr)
library(purrr)
library(dplyr)
library(readr)
library(data.table)
library(microbenchmark)
library(curl)
library(jsonlite)

# Cargar funciones
source("functions.R")

# Crear directorios
dir.create("data", showWarnings = FALSE)
dir.create("outputs", showWarnings = FALSE)

# Ejercicio 1: Descarga automatizada

urls <- c(
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2022/esi_2022.csv?sfvrsn=9c939ccc_4&download=true", #nolint
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2021/esi_2021.csv?sfvrsn=bead03fb_4&download=true", #nolint
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020-personas.csv?sfvrsn=66c7160_4&download=true", #nolint
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true", #nolint
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true" #nolint
)

nombres <- map_chr(urls, extraer_nombre)

print(nombres)

# Descarga masiva de las bases de datos

rutas <- map_chr(urls, descargar_archivo)

print(rutas)

# Verificar archivos descargados

list.files("data")

file.exists(rutas)

# Ejercicio 2: Lectura masiva de archivos

bases <- map(rutas, leer_archivo)

names(bases) <- str_extract(rutas, "[0-9]{4}")

# Ejercicio 3.1: Personas y hogares

tabla1 <- map(bases, resumen_personas_hogares)

tabla1 <- bind_rows(tabla1, .id = "version")

print(tabla1)

# Ejercicio 3.2: Estadisticos de ingresos

resumen_ingresos <- function(datos) {

  ingresos <- datos[ocup_ref == 1, ing_t_p]

  data.table(
    minimo = min(ingresos, na.rm = TRUE),
    maximo = max(ingresos, na.rm = TRUE),
    media = mean(ingresos, na.rm = TRUE),
    p10 = quantile(ingresos, 0.10, na.rm = TRUE),
    p90 = quantile(ingresos, 0.90, na.rm = TRUE)
  )
}

# Ejercicio 4: Estrategia 1 - Purrr

resultado_purrr <- estadisticos_purrr(bases)

print(resultado_purrr)

# Ejercicio 4: Consolidacion de bases

base_consolidada <- map(bases, function(x) {
  x[, .(ocup_ref, ing_t_p)]
})

base_consolidada <- bind_rows(
  base_consolidada,
  .id = "version"
)

# Ejercicio 4: Estrategía 2

resultado_dplyr <- estadisticos_dplyr(base_consolidada)

print(resultado_dplyr)

# Ejercicio 4: Estrategia 3

resultado_dt_lista <- estadisticos_dt_lista(bases)

print(resultado_dt_lista)

# Ejercicio 4: Estrategia 4

resultado_dt_consolidado <- estadisticos_dt_consolidado(
  base_consolidada
)

print(resultado_dt_consolidado)