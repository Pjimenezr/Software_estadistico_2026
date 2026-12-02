# Funciones del proyecto ESI 2018-2022

# Ejercicio 1: Funciones de descarga
extraer_nombre <- function(url) {
  str_extract(url, "[^/]+\\.csv")
}
descargar_archivo <- function(url, carpeta = "data") {
  
  if (!dir.exists(carpeta)) {
    dir.create(carpeta, recursive = TRUE)
  }
  
  nombre <- extraer_nombre(url)
  
  ruta <- file.path(carpeta, nombre)
  
  if (!file.exists(ruta)) {
    download.file(url, destfile = ruta, mode = "wb")
  }
  
  return(ruta)
}
# Ejercicio 2: Funciones de lectura

leer_archivo <- function(ruta) {
  
  tabla <- fread(ruta,
                 sep = "auto",
                 dec = "auto")
  
  return(tabla)
}

# Ejercicio 3: Funciones para indicadores

# Ejercicio 4: Funciones para comparar eficiencia