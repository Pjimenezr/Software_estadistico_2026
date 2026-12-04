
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

