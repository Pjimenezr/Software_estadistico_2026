
library(stringr)
library(purrr)
library(dplyr)
library(tibble)
library(data.table)
library(microbenchmark)

source("functions.R")

dir.create("data", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs", showWarnings = FALSE, recursive = TRUE)

urls <- c(
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2022/esi_2022.csv?sfvrsn=9c939ccc_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2021/esi_2021.csv?sfvrsn=bead03fb_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020-personas.csv?sfvrsn=66c7160_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true"
)

nombres <- map_chr(urls, obtener_nombre_archivo)
walk2(urls, nombres, \(u, n) descargar_base(u, n, carpeta = "data"))

rutas <- file.path("data", nombres)
rutas_ok <- rutas[file.exists(rutas)]
bases <- map(rutas_ok, leer_base)
names(bases) <- str_extract(basename(rutas_ok), "20\\d{2}")

tabla_1 <- resumir_personas_hogares(bases)
tabla_2 <- resumir_ingreso_principal(bases)

print(tabla_1)
print(tabla_2)

datos_apilados_dt <- apilar_ingresos(bases)
datos_apilados_df <- as_tibble(datos_apilados_dt)

r1 <- estrategia_1_purrr(bases)
r2 <- estrategia_2_dplyr(datos_apilados_df)
r3 <- estrategia_3_dt_lista(bases)
r4 <- estrategia_4_dt_apilada(datos_apilados_dt)

print(r1)
print(r2)
print(r3)
print(r4)

set.seed(2026)
tiempos <- microbenchmark(
  e1_purrr_lista   = estrategia_1_purrr(bases),
  e2_dplyr_apilada = estrategia_2_dplyr(datos_apilados_df),
  e3_dt_lista      = estrategia_3_dt_lista(bases),
  e4_dt_apilada    = estrategia_4_dt_apilada(datos_apilados_dt),
  times = 10L
)

print(tiempos)

saveRDS(
  list(
    tabla_1 = tabla_1,
    tabla_2 = tabla_2,
    r1 = r1,
    r2 = r2,
    r3 = r3,
    r4 = r4,
    tiempos = tiempos
  ),
  file = file.path("outputs", "resultados.rds")
)

