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
  
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020-personas.csv?sfvrsn=66c7160_4&download=true",
  
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true",
  
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true"
)

nombres <- map_chr(urls, extraer_nombre)

print(nombres)

# Descarga automatizada de las bases

options(timeout = 600)

# Enlaces de respaldo sin modificar el vector original
respaldos <- rep(list(NULL), length(urls))

respaldos[[3]] <- "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020--personas.csv?sfvrsn=4d0d87ad_9&download=true"

# Descarga automatizada con respaldo
rutas <- map2_chr(urls, respaldos, function(url, respaldo) {
  descargar_archivo(url, url_respaldo = respaldo)
})

print(rutas)

# Ejercicio 2: Lectura de archivos
bases <- map(rutas, leer_archivo)

names(bases) <- str_extract(nombres, "[0-9]{4}")

# Verificar las dimensiones de las bases

map(bases, dim)

# Ejercicio 3: Construccion de indicadores

# Tabla 1: Cantidad de personas y hogares
tabla1 <- map(bases, contar_personas_hogares) |>
  list_rbind(names_to = 'Anio') |>
  arrange(Anio)

print(tabla1)



# Tabla 2: Ingresos de personas ocupadas
tabla2 <- map(bases, estadisticos_ingresos) |>
  list_rbind(names_to = 'Anio') |>
  arrange(Anio)

print(tabla2)

# Ejercicio 4: Comparacion de eficiencia

# Seleccion de variables para la comparacion
bases_comp <- map(bases, function(x) {
  x[, .(cae_general, ing_t_p)]
})

# Ejecucion de las cuatro estrategias
resultado1 <- estrategia1(bases_comp)
resultado2 <- estrategia2(bases_comp)
resultado3 <- estrategia3(bases_comp)
resultado4 <- estrategia4(bases_comp)

# Verificacion de equivalencia
stopifnot(
  isTRUE(all.equal(resultado1, resultado2)),
  isTRUE(all.equal(resultado1, resultado3)),
  isTRUE(all.equal(resultado1, resultado4))
)

print(resultado1)

# Comparacion de tiempos de ejecucion
set.seed(123)

comparacion <- microbenchmark(
  Purrr = estrategia1(bases_comp),
  Dplyr = estrategia2(bases_comp),
  DT_lista = estrategia3(bases_comp),
  DT_apilado = estrategia4(bases_comp),
  times = 20,
  unit = "ms"
)

tabla_tiempos <- summary(comparacion, unit = "ms") |>
  arrange(median)

print(tabla_tiempos)
