library(data.table)
library(stringr)
library(dplyr)
library(purrr)
library(microbenchmark)

# ------------------------------------------------------------------------------
# Ejercicio 1: Función de descarga
# ------------------------------------------------------------------------------
descargar_base <- function(url, nombre_archivo){
  
  if(!dir.exists("data")) dir.create("data")
  
  ruta <- paste0("data/", nombre_archivo)
  
  if(!file.exists(ruta)){
    # Aumentamos el tiempo de espera a 300 seg (5 min) para que el archivo de 2018 no falle por peso
    options(timeout = 300) 
    
    tryCatch({
      download.file(url = url, destfile = ruta, mode = "wb")
      cat("Descargado:", nombre_archivo, "\n")
    }, error = function(e){
      cat("No se pudo descargar:", nombre_archivo, "(Puede ser error del servidor INE)\n")
    })
  } else {
    cat("Ya existe:", nombre_archivo, "\n")
  }
}

# ------------------------------------------------------------------------------
# Ejercicio 2: Función de lectura y estandarización
# ------------------------------------------------------------------------------
leer_base_esi <- function(nombre_archivo){
  
  # Leer con data.table (fread es mucho más rápido)
  df <- fread(paste0("data/", nombre_archivo), encoding = "Latin-1")
  
  # Estandarizar variables (setnames es la versión rápida de rename de data.table)
  if("idrph" %in% names(df)) setnames(df, "idrph", "id_persona")
  if("id_identificacion" %in% names(df)) setnames(df, "id_identificacion", "id_hogar")
  if("a1" %in% names(df)) setnames(df, "a1", "trabajo")
  
  # Buscar el ingreso según el año
  if("ing_t_i_ai" %in% names(df)) setnames(df, "ing_t_i_ai", "ingreso")
  else if("ing_t_p" %in% names(df)) setnames(df, "ing_t_p", "ingreso")
  else if("e5" %in% names(df)) setnames(df, "e5", "ingreso")
  else if("e2_1" %in% names(df)) setnames(df, "e2_1", "ingreso")
  
  # Crear columnas vacías si no se encontraron
  if(!("id_persona" %in% names(df))) df[, id_persona := NA]
  if(!("id_hogar" %in% names(df))) df[, id_hogar := NA]
  if(!("trabajo" %in% names(df))) df[, trabajo := NA]
  if(!("ingreso" %in% names(df))) df[, ingreso := NA]
  
  # Asegurar formato numérico
  df[, trabajo := as.numeric(trabajo)]
  df[, ingreso := as.numeric(ingreso)]
  
  # Extraer el año desde el nombre del archivo
  df[, anio := str_extract(nombre_archivo, "\\d{4}")]
  
  return(df)
}

# ------------------------------------------------------------------------------
# Ejercicio 4: Estrategias de eficiencia
# ------------------------------------------------------------------------------

# Estrategia 1: Lista de tablas utilizando purrr (exigido)
est_1_purrr <- function(lista){
  map_dfr(lista, function(df) {
    df[trabajo == 1, .(
      media = mean(ingreso, na.rm = TRUE),
      sd = sd(ingreso, na.rm = TRUE),
      cv = sd(ingreso, na.rm = TRUE) / mean(ingreso, na.rm = TRUE)
    ), by = anio]
  })
}

# Estrategia 2: Tablas apiladas utilizando dplyr (exigido)
est_2_dplyr <- function(lista){
  bind_rows(lapply(lista, as.data.frame)) %>% # Convertimos a data.frame para dplyr
    filter(trabajo == 1) %>%
    group_by(anio) %>%
    summarise(
      media = mean(ingreso, na.rm = TRUE),
      sd = sd(ingreso, na.rm = TRUE),
      cv = sd(ingreso, na.rm = TRUE) / mean(ingreso, na.rm = TRUE),
      .groups = "drop"
    )
}

# Estrategia 3: Lista de tablas con data.table (lógica de tu amigo)
est_3_dt_lista <- function(lista){
  rbindlist(lapply(lista, function(df){
    df[trabajo == 1, .(
      media = mean(ingreso, na.rm = TRUE),
      sd = sd(ingreso, na.rm = TRUE),
      cv = sd(ingreso, na.rm = TRUE) / mean(ingreso, na.rm = TRUE)
    ), by = anio]
  }))
}

# Estrategia 4: Tablas apiladas con data.table (lógica de tu amigo)
est_4_dt_apilada <- function(lista){
  dt <- rbindlist(lista)
  dt[trabajo == 1, .(
    media = mean(ingreso, na.rm = TRUE),
    sd = sd(ingreso, na.rm = TRUE),
    cv = sd(ingreso, na.rm = TRUE) / mean(ingreso, na.rm = TRUE)
  ), by = anio]
}

