# Función para extraer nombres de archivos

extraer_nombre <- function(url) {
  str_extract(url, "[^/]+\\.csv")
}

# Función para descargar archivos

descargar_archivo <- function(url, directorio = "data") {

  nombre <- extraer_nombre(url)
  ruta <- file.path(directorio, nombre)
  anio <- str_extract(nombre, "\\d{4}")

  if (file.exists(ruta) && file.size(ruta) > 0) {
    return(ruta)
  }

  descarga <- function(enlace) {
    estado <- download.file(enlace, ruta, mode = "wb")

    if (estado != 0) {
      stop("Error de descarga")
    }
  }

  tryCatch(
    descarga(url),
    error = function(e) {

      message("Buscando enlace actualizado para ", anio)

      unlink(ruta)

      nueva_url <- buscar_csv_esi(anio)

      descarga(nueva_url)
    }
  )

  return(ruta)
}

# Función para consultar el catálogo del INE
consultar_catalogo_esi <- function(accion, carpeta) {

  portal <- paste0(
    "https://www.ine.gob.cl/estadisticas-por-tema/",
    "mercado-laboral/encuesta-suplementaria-de-ingresos"
  )

  solicitud <- curl::new_handle(
    postfields = paste0("idFolder=", carpeta),
    timeout = 30
  )

  curl::handle_setheaders(
    solicitud,
    "X-Requested-With" = "XMLHttpRequest",
    "Content-Type" = "application/x-www-form-urlencoded"
  )

  respuesta <- curl::curl_fetch_memory(
    paste0(portal, "/", accion, "/"),
    solicitud
  )

  if (respuesta$status_code != 200) {
    stop("Error al consultar el catálogo del INE")
  }

  jsonlite::fromJSON(rawToChar(respuesta$content))
}

# Función para buscar el enlace actualizado del CSV de ESI
buscar_csv_esi <- function(anio) {

  categoria_csv <- "52c9311a-8710-448f-95a3-857e1d7db139"

  carpetas <- consultar_catalogo_esi(
    "hijosCarpeta", categoria_csv
  )$folder

  carpeta <- carpetas$Id[carpetas$Titulo == anio]

  documentos <- consultar_catalogo_esi(
    "getArchivos", carpeta
  )$documento

  enlaces <- documentos$Url

  patron <- paste0(
    "esi[-_]", anio, "([-_]+personas)?\\.csv"
  )

  enlace <- enlaces[str_detect(enlaces, patron)]

  enlace <- str_replace(enlace, "^http://", "https://")

  if (length(enlace) != 1) {
    stop("No se encontró un único CSV para el año ", anio)
  }

  return(enlace)
}

leer_archivo <- function(archivo) {

  datos <- fread(
    archivo,
    sep = "auto",
    dec = "auto",
    header = TRUE,
    na.strings = c("", "NA"),
    colClasses = list(character = "id_identificacion")
  )

  return(datos)
}

resumen_personas_hogares <- function(datos) {

  datos[, .(
    personas = .N,
    hogares = uniqueN(id_identificacion, na.rm = TRUE)
  )]
}

resumen_ingresos <- function(datos) {

  ingresos <- datos[ocup_ref == 1, ing_t_p]

  data.table(
    minimo = min(ingresos, na.rm = TRUE),
    maximo = max(ingresos, na.rm = TRUE),
    media = mean(ingresos, na.rm = TRUE),
    p10 = quantile(ingresos, 0.10, na.rm = TRUE),
    p90 = quantile(ingresos, 0.90, na.rm = TRUE)
  )
}