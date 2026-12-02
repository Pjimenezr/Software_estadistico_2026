# Evaluacion Final Unidad 3 - IES-224
# Integrantes: Franchesca Manriquez y Pablo Iracheta
# Profesor: Pablo Jimenez Rodriguez

library(stringr)
library(purrr)
library(dplyr)
library(data.table)
library(microbenchmark)

source("functions.R")

# Ejercicio 1: Descarga automatizada de datos

urls <- c(
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2022/esi_2022.csv?sfvrsn=9c939ccc_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2021/esi_2021.csv?sfvrsn=bead03fb_4&download=true",
  # Se actualiza la URL de 2020 debido a que
  # el enlace original del enunciado devuelve un error HTTP 404.
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020--personas.csv?sfvrsn=4d0d87ad_9&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true"
)
nombres <- map_chr(urls, extraer_nombre)

print(nombres)

# Descarga automatizada de las bases

options(timeout = 600)

rutas <- map_chr(urls, descargar_archivo)

print(rutas)

# Ejercicio 2: Lectura de archivos
bases <- map(rutas, leer_archivo)

names(bases) <- str_extract(nombres, "[0-9]{4}")

# Verificar las dimensiones de las bases

map(bases, dim)

# Ejercicio 3: Construccion de indicadores

# Ejercicio 4: Comparacion de eficiencia