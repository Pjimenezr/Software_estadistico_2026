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
