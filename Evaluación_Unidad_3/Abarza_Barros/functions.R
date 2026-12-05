# Ejercicio 1: Descarga autonomatizada de datos
# 3.1 Extraer nombres de archivos

extraer_nombre <- function(url) {
  str_extract(url, "[^/]+\\.csv")
}


# Ejercicio 3.2: Función de descarga

descargar_archivo <- function(url, directorio ="data") {
  nombre <- extraer_nombre(url)
  ruta <- file.path(directorio, nombre)
  ## Dado el problema con la URL misteriosa toco investigar que hacer sin modificar la URL original
  ## Creamos una función que tomaba la URL, si daba error##
  tryCatch(download.file(url, ruta, mode = "wb"),
           error=function(e)  {
             if (str_detect(url, "esi-2020-personas")) {
               nueva_url <- str_replace(
                 url,
                 "esi-2020-personas",
                 "esi-2020--personas"
               )
               nueva_url <- str_replace(
                 nueva_url,
                 "66c7160_4",
                 "4d0d87ad_9"
               )
               download.file(nueva_url, ruta, mode = "wb")
             } else {
               stop(e)
             }
           }
  )
  
  return(ruta)
}

# Ejercicio 2 (Ítem 4.1): Función generalizable de lectura

leer_base_esi <- function(ruta_archivo) {
  # fread detecta automáticamente el delimitador (, o ;), encoding y tipos de datos
  df <- data.table::fread(ruta_archivo, data.table = FALSE)
  
  # Estandarizamos nombres de columnas a minúsculas para evitar errores entre años
  names(df) <- tolower(names(df))
  
  # Extraemos el año desde el nombre del archivo usando expresiones regulares
  anio <- stringr::str_extract(basename(ruta_archivo), "20\\d{2}")
  df$version_esi <- as.integer(anio)
  
  return(df)
}


# Ejercicio 3 (Ítem 5.1): Tabla 1 - Personas y hogares

construir_tabla_personas_hogares <- function(lista_bases) {
  purrr::map_dfr(lista_bases, function(df) {
    # Nota: Verifica en el diccionario INE el identificador de hogar exacto 
    # (usualmente 'id_identificacion' o 'idrph')
    col_hogar <- intersect(c("id_identificacion", "idrph", "id_hogar"), names(df))[1]
    
    tibble::tibble(
      version_encuesta = unique(df$version_esi),
      numero_personas  = nrow(df),
      numero_hogares   = dplyr::n_distinct(df[[col_hogar]], na.rm = TRUE)
    )
  }) |> 
    dplyr::arrange(version_encuesta)
}



# Ejercicio 3 (Ítem 5.2): Tabla 2 - Estadísticos de ingresos del trabajo principal

construir_tabla_ingresos <- function(lista_bases) {
  purrr::map_dfr(lista_bases, function(df) {
    # En la ESI del INE:
    # - 'ocup_ref' == 1 identifica a las personas ocupadas en la semana de referencia
    # - 'ing_t_p' corresponde al ingreso del trabajo principal
    df_ocupados <- df |> 
      dplyr::filter(ocup_ref == 1, !is.na(ing_t_p))
    
    tibble::tibble(
      version_encuesta = unique(df$version_esi),
      minimo           = min(df_ocupados$ing_t_p, na.rm = TRUE),
      maximo           = max(df_ocupados$ing_t_p, na.rm = TRUE),
      media            = mean(df_ocupados$ing_t_p, na.rm = TRUE),
      percentil_10     = quantile(df_ocupados$ing_t_p, probs = 0.10, na.rm = TRUE),
      percentil_90     = quantile(df_ocupados$ing_t_p, probs = 0.90, na.rm = TRUE)
    )
  }) |> 
    dplyr::arrange(version_encuesta)
}


estrategia_1 <- function(lista_bases) {
  purrr::map(lista_bases, function(df) {
    df_ocupados <- df |>
      dplyr::filter(ocup_ref == 1, !is.na(ing_t_p))
    tibble::tibble(
      version_encuesta = unique(df$version_esi),
      media = mean(df_ocupados$ing_t_p),
      desviacion = sd(df_ocupados$ing_t_p),
      cv = desviacion / media * 100
    )
  }) |>
    purrr::list_rbind() |>
    dplyr::arrange(version_encuesta)
}
# Estrategia 2: Tablas apiladas utilizando dplyr

estrategia_2 <- function(lista_bases) {
  dplyr::bind_rows(lista_bases) |>
    dplyr::filter(ocup_ref == 1, !is.na(ing_t_p)) |>
    dplyr::group_by(version_esi) |>
    dplyr::summarise(
      media = mean(ing_t_p),
      desviacion = sd(ing_t_p),
      cv = desviacion / media * 100,
      .groups = "drop"
    ) |>
    dplyr::rename(version_encuesta = version_esi) |>
    dplyr::arrange(version_encuesta)
}

# Función propia basada en data.table

resumen_dt <- function(df) {
  dt <- data.table::as.data.table(df)
  dt[ocup_ref == 1 & !is.na(ing_t_p),
     .(
       media = mean(ing_t_p),
       desviacion = sd(ing_t_p),
       cv = sd(ing_t_p) / mean(ing_t_p) * 100
     ),
     by = .(version_encuesta = version_esi)]
}

# Estrategia 3: Lista de tablas

estrategia_3 <- function(lista_bases) {
  resultados <- lapply(lista_bases, resumen_dt)
  tabla <- data.table::rbindlist(resultados)
  tabla[order(version_encuesta)]
}

# Estrategia 4: Tablas apiladas utilizando data.table

estrategia_4 <- function(lista_bases) {
  dt <- data.table::rbindlist(
    lista_bases,
    use.names = TRUE,
    fill = TRUE
  )
  tabla <- resumen_dt(dt)
  tabla[order(version_encuesta)]
}

