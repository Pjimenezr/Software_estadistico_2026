# Evaluación Final - Manejo de Software Estadístico
# Encuesta Suplementaria de Ingresos 2018-2022

# Paquetes necesarios
# Paquetes necesarios

library(stringr)
library(purrr)
library(dplyr)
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

tabla2 <- map(bases, resumen_ingresos)

tabla2 <- bind_rows(tabla2, .id = "version")

print(tabla2)

# Ejercicio 4: Estrategia 1 - Purrr

resultado_purrr <- estadisticos_purrr(bases)

print(resultado_purrr)

# Ejercicio 4: Consolidacion de bases

base_consolidada <- consolidar_bases(bases)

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

# Verificacion de equivalencia

referencia <- estandarizar_resultado(resultado_purrr)

print(all.equal(
  referencia,
  estandarizar_resultado(resultado_dplyr)
))

print(all.equal(
  referencia,
  estandarizar_resultado(resultado_dt_lista)
))

print(all.equal(
  referencia,
  estandarizar_resultado(resultado_dt_consolidado)
))

# Comparacion de tiempos de ejecucion

comparacion <- microbenchmark(

  purrr = estadisticos_purrr(bases),

  dplyr = estadisticos_dplyr(base_consolidada),

  dt_lista = estadisticos_dt_lista(bases),

  dt_consolidado = estadisticos_dt_consolidado(
    base_consolidada
  ),

  times = 20L,
  unit = "ms"
)

print(comparacion)

# Comparacion incluyendo el costo de consolidacion

comparacion_completa <- microbenchmark(

  purrr = estadisticos_purrr(bases),

  dplyr = estadisticos_dplyr(
    consolidar_bases(bases)
  ),

  dt_lista = estadisticos_dt_lista(bases),

  dt_consolidado = estadisticos_dt_consolidado(
    consolidar_bases(bases)
  ),

  times = 20L,
  unit = "ms"
)

print(comparacion_completa)