library(stringr)
library(purrr)
library(data.table)

obtener_nombre_archivo <- function(url, normalizar_guiones = FALSE) {
  nombre <- str_extract(url, "[^/]+(?=\\?)")
  if (isTRUE(normalizar_guiones)) {
    nombre <- str_replace_all(nombre, "-", "_")
  }
  nombre
}


resolver_url_esi <- function(url) {
  if (str_detect(url, "esi-2020-personas\\.csv")) {
    return(url)
  }
  url
}


descargar_base <- function(url, nombre, carpeta = "data") {
  dir.create(carpeta, showWarnings = FALSE, recursive = TRUE)
  url_efectiva <- resolver_url_esi(url)
  ruta <- file.path(carpeta, nombre)
  
  tryCatch(
    {
      download.file(url_efectiva, destfile = ruta, mode = "wb", quiet = TRUE)
      ruta
    },
    error = function(e) {
      message("Error al descargar ", nombre, ": ", e$message)
      NULL
    }
  )
}


leer_base <- function(ruta, encoding = "Latin-1") {
  dt <- fread(ruta, encoding = encoding, showProgress = FALSE)
  as.data.table(dt)
}
