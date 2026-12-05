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

# Ejercicio 3: Estadisticos descriptivos de ingresos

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

# Ejercicio 4: Estrategia 1 - Purrr

estadisticos_purrr <- function(bases) {

  map_dfr(bases, function(datos) {

    ingresos <- datos[ocup_ref == 1, ing_t_p]

    media <- mean(ingresos, na.rm = TRUE)
    desviacion <- sd(ingresos, na.rm = TRUE)

    data.frame(
      media = media,
      desviacion = desviacion,
      cv = desviacion / media * 100
    )

  }, .id = "version")
}

# Ejercicio 4: Estrategia 2 - dplyr

estadisticos_dplyr <- function(datos) {

  datos %>%
    dplyr::filter(ocup_ref == 1) %>%
    dplyr::group_by(version) %>%
    dplyr::summarise(
      media = mean(ing_t_p, na.rm = TRUE),
      desviacion = sd(ing_t_p, na.rm = TRUE),
      cv = desviacion / media * 100,
      .groups = "drop"
    )
}

# Ejercicio 4: Estrategia 3 - data.table sobre lista

estadisticos_dt_lista <- function(bases) {

  resultados <- vector("list", length(bases))

  for (i in seq_along(bases)) {

    resultados[[i]] <- bases[[i]][ocup_ref == 1, .(
      version = names(bases)[i],
      media = mean(ing_t_p, na.rm = TRUE),
      desviacion = sd(ing_t_p, na.rm = TRUE)
    )]

  }

  tabla <- rbindlist(resultados)

  tabla[, cv := desviacion / media * 100]

  return(tabla)
}

# Ejercicio 4: Estrategia 4 - data.table consolidado

estadisticos_dt_consolidado <- function(datos) {

  tabla <- datos[ocup_ref == 1, .(
    media = mean(ing_t_p, na.rm = TRUE),
    desviacion = sd(ing_t_p, na.rm = TRUE)
  ), by = version]

  tabla[, cv := desviacion / media * 100]

  return(tabla)
}

# Funcion para estandarizar los resultados

estandarizar_resultado <- function(tabla) {

  tabla <- as.data.frame(tabla)

  tabla <- tabla[order(tabla$version), ]

  rownames(tabla) <- NULL

  return(tabla)
}

# Funcion para consolidar las bases

consolidar_bases <- function(bases) {

  seleccion <- map(bases, function(x) {
    x[, .(ocup_ref, ing_t_p)]
  })

  bind_rows(seleccion, .id = "version")
}

