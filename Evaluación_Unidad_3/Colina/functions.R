# functions.R  -  Funciones del proyecto ESI 2018-2022

# Variables de la ESI que se usan en el proyecto.
VAR_HOGAR <- "id_identificacion"   # identificador del hogar
VAR_OCUP  <- "ocup_ref"            # condición de ocupación (1 = ocupado)
VAR_ING   <- "ing_t_d"             # ingreso del trabajo principal

# EJERCICIO 1: nombres de archivos y descarga

# Extrae el nombre del archivo .csv desde una URL
# Ej: ".../2022/esi_2022.csv?sfvrsn=..." -> "esi_2022.csv"
extraer_nombre <- function(url) {
  str_extract(url, "[^/]+\\.csv")
}

# Estandariza una URL: devuelve las URLs que se van a probar, en orden.
#  1) la URL original
#  2) la misma carpeta, pero con los nombres de archivo que usa el INE en otros años
#     (esi_AAAA.csv, esi-AAAA-personas.csv, ...), con "?download=true" y sin parámetros
estandarizar_url <- function(url) {
  base    <- str_remove(url, "\\?.*$")             # URL sin parámetros
  carpeta <- str_remove(base, "[^/]+$")             # ".../csv_esi/2020/"
  anio    <- str_extract(carpeta, "\\d{4}(?=/$)")   # "2020" (carpeta del archivo)

  nombres <- unique(c(str_extract(base, "[^/]+$"),
                      paste0("esi-", anio, "-personas.csv"),
                      paste0("esi_", anio, ".csv"),
                      paste0("esi-", anio, "---personas.csv"),
                      paste0("esi_", anio, "_personas.csv"),
                      paste0("esi-", anio, ".csv")))
  candidatas <- paste0(carpeta, nombres)

  unique(c(url, paste0(candidatas, "?download=true"), candidatas))
}

# Descarga UNA base y la guarda en la carpeta indicada.
# Si el archivo ya existe, no lo vuelve a descargar.
# Si la URL original falla, prueba con las versiones estandarizadas.
descargar_base <- function(url, nombre, carpeta = "data") {
  if (!dir.exists(carpeta)) dir.create(carpeta, recursive = TRUE)

  destino <- file.path(carpeta, nombre)
  if (file.exists(destino)) return(destino)

  temporal <- paste0(destino, ".tmp")     # se descarga a un archivo temporal
  on.exit(unlink(temporal))               # si algo falla, se borra el temporal

  for (u in estandarizar_url(url)) {
    ok <- tryCatch({
      suppressWarnings(download.file(u, destfile = temporal, mode = "wb", quiet = TRUE,
                                     headers = c("User-Agent" = "Mozilla/5.0")))
      # el archivo debe existir, no estar vacío y no ser una página web
      file.exists(temporal) && file.size(temporal) > 0 &&
        !str_detect(readLines(temporal, n = 1, warn = FALSE), "^\\s*<")
    }, error = function(e) FALSE)

    if (isTRUE(ok)) {
      if (u != url) message("Se descargó ", nombre, " usando la URL estandarizada: ", u)
      file.rename(temporal, destino)
      return(destino)
    }
  }
  stop("No se pudo descargar ", nombre, ". URLs probadas:\n",
       paste(estandarizar_url(url), collapse = "\n"), call. = FALSE)
}

# EJERCICIO 2: lectura de archivos

# Si una columna de texto en realidad son números con coma decimal
# (ej: "1234,5"), la convierte a numérica. Si no, la deja igual.
convertir_coma <- function(x) {
  es_numero <- is.na(x) | x == "" | str_detect(x, "^-?[0-9]+(,[0-9]+)?$")
  if (all(es_numero) && any(str_detect(x, ","), na.rm = TRUE)) {
    as.numeric(str_replace(x, ",", "."))
  } else {
    x
  }
}

# Lee UNA base. fread() detecta solo el separador (; , | tab) de cada archivo.
leer_base <- function(ruta) {
  df <- fread(ruta, data.table = FALSE)
  names(df) <- tolower(names(df))                     # nombres en minúscula
  df <- df %>% mutate(across(where(is.character), convertir_coma))
  as_tibble(df)
}

verificar_variables <- function(lista) {
  necesarias <- c(VAR_HOGAR, VAR_OCUP, VAR_ING)
  walk2(lista, names(lista), function(df, version) {
    faltan <- setdiff(necesarias, names(df))
    if (length(faltan) > 0) {
      stop("En la ESI ", version, " faltan las variables: ",
           paste(faltan, collapse = ", "),
           ". Revise el diccionario del INE y ajuste VAR_* en functions.R")
    }
  })
  invisible(TRUE)
}

# EJERCICIO 3: tablas resumen

# Tabla 1: personas y hogares por versión
tabla_personas_hogares <- function(lista) {
  imap(lista, function(df, version) {
    tibble(version = version,
           personas = nrow(df),
           hogares = n_distinct(df[[VAR_HOGAR]]))
  }) %>% bind_rows()
}

# Tabla 2: estadísticos del ingreso del trabajo principal (ocupados, sin ponderar)
tabla_ingresos <- function(lista) {
  imap(lista, function(df, version) {
    x <- df[[VAR_ING]][df[[VAR_OCUP]] %in% 1]   # solo ocupados
    x <- x[!is.na(x)]
    tibble(version = version,
           n = length(x),
           minimo = min(x),
           maximo = max(x),
           media = mean(x),
           p10 = as.numeric(quantile(x, 0.10)),
           p90 = as.numeric(quantile(x, 0.90)))
  }) %>% bind_rows()
}

# EJERCICIO 4: cuatro estrategias (media, desv. estándar y CV)

# 1) Lista de tablas con purrr
resumen_purrr <- function(lista) {
  lista %>%
    map(function(df) {
      df %>%
        filter(.data[[VAR_OCUP]] == 1) %>%
        summarise(media = mean(.data[[VAR_ING]], na.rm = TRUE),
                  sd = sd(.data[[VAR_ING]], na.rm = TRUE))
    }) %>%
    bind_rows(.id = "version") %>%
    mutate(cv = sd / media)
}

# 2) Tablas apiladas con dplyr
resumen_dplyr_apilado <- function(lista) {
  lista %>%
    map(function(df) select(df, ocup = all_of(VAR_OCUP), ing = all_of(VAR_ING))) %>%
    bind_rows(.id = "version") %>%
    filter(ocup == 1) %>%
    group_by(version) %>%
    summarise(media = mean(ing, na.rm = TRUE),
              sd = sd(ing, na.rm = TRUE)) %>%
    mutate(cv = sd / media)
}

# 3) Lista de tablas con una función propia basada en data.table
resumen_dt <- function(dt) {
  dt[get(VAR_OCUP) == 1,
     .(media = mean(get(VAR_ING), na.rm = TRUE),
       sd = sd(get(VAR_ING), na.rm = TRUE))]
}

resumen_dt_lista <- function(lista_dt) {
  res <- rbindlist(map(lista_dt, resumen_dt), idcol = "version")
  res[, cv := sd / media]
  res
}

# 4) Tablas apiladas con data.table
resumen_dt_apilado <- function(lista_dt) {
  apilado <- rbindlist(
    map(lista_dt, function(dt) dt[, .(ocup = get(VAR_OCUP), ing = get(VAR_ING))]),
    idcol = "version")
  res <- apilado[ocup == 1,
                 .(media = mean(ing, na.rm = TRUE), sd = sd(ing, na.rm = TRUE)),
                 by = version]
  res[, cv := sd / media]
  res
}

# Deja un resultado en un formato común para poder compararlos
ordenar_resultado <- function(r) {
  r <- as.data.frame(r)[, c("version", "media", "sd", "cv")]
  r <- r[order(r$version), ]
  rownames(r) <- NULL
  r
}
