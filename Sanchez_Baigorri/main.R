# ==============================================================================
# main.R
# Script principal: Ejecuta todo el proyecto ESI
# ==============================================================================

# Cargar librerías y traer las funciones del otro archivo
library(data.table)
library(stringr)
library(dplyr)
library(purrr)
library(microbenchmark)

source("functions.R")

# 1. DESCARGA MASIVA (Usando walk2 de purrr, exigido en la pauta)
urls <- c(
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2022/esi_2022.csv?sfvrsn=9c939ccc_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2021/esi_2021.csv?sfvrsn=bead03fb_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020-personas.csv?sfvrsn=66c7160_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true",
  "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true"
)

# Expresión regular para sacar los nombres de los archivos
nombres_archivos <- str_extract(urls, "[^/]+\\.csv")

# Ejecutar la descarga
walk2(urls, nombres_archivos, descargar_base)

# 2. LECTURA MASIVA (Usando map de purrr, exigido en la pauta)
archivos_descargados <- list.files("data", pattern = "\\.csv$", full.names = FALSE)
lista_esi <- map(archivos_descargados, leer_base_esi)

# 3. CONSTRUCCIÓN TABLA 1: Personas y Hogares
tabla_1 <- rbindlist(lapply(lista_esi, function(df){
  data.table(
    Version_Encuesta = df$anio[1],
    Numero_Personas = uniqueN(df$id_persona),
    Numero_Hogares = uniqueN(df$id_hogar)
  )
}))
cat("\n--- TABLA 1: PERSONAS Y HOGARES ---\n")
print(tabla_1)

# 4. CONSTRUCCIÓN TABLA 2: Ingresos
tabla_2 <- rbindlist(lapply(lista_esi, function(df){
  ocupados <- df[trabajo == 1]
  if(nrow(ocupados) == 0) return(NULL)
  
  ocupados[, .(
    Version_Encuesta = first(anio),
    Minimo = min(ingreso, na.rm = TRUE),
    Maximo = max(ingreso, na.rm = TRUE),
    Media = mean(ingreso, na.rm = TRUE),
    Percentil_10 = quantile(ingreso, 0.10, na.rm = TRUE),
    Percentil_90 = quantile(ingreso, 0.90, na.rm = TRUE)
  )]
}))
cat("\n--- TABLA 2: ESTADÍSTICOS DE INGRESO ---\n")
print(tabla_2)

# 5. COMPARACIÓN DE EFICIENCIA (Benchmark)
# Limpiamos las listas para que la comparación sea justa
lista_limpia <- lapply(lista_esi, function(df){
  df[, .(id_persona, id_hogar, trabajo, ingreso, anio)]
})

cat("\n--- INICIANDO BENCHMARK (5 ITERACIONES) ---\n")
res_benchmark <- microbenchmark(
  Purrr_Lista = est_1_purrr(lista_limpia),
  Dplyr_Apilada = est_2_dplyr(lista_limpia),
  DT_Lista = est_3_dt_lista(lista_limpia),
  DT_Apilada = est_4_dt_apilada(lista_limpia),
  times = 5
)
print(res_benchmark)

