# Funciones del proyecto ESI 2018-2022

# Ejercicio 1: Funciones de descarga
extraer_nombre <- function(url) {
  str_extract(url, "[^/]+\\.csv")
}
descargar_archivo <- function(url, carpeta = "data",
                              url_respaldo = NULL) {
  
  if (!dir.exists(carpeta)) {
    dir.create(carpeta, recursive = TRUE)
  }
  
  intentar_descarga <- function(enlace) {
    
    nombre <- extraer_nombre(enlace)
    ruta <- file.path(carpeta, nombre)
    
    if (!file.exists(ruta)) {
      
      temporal <- tempfile(tmpdir = carpeta)
      on.exit(unlink(temporal), add = TRUE)
      
      estado <- download.file(
        enlace,
        destfile = temporal,
        mode = "wb"
      )
      
      if (estado != 0 || !file.rename(temporal, ruta)) {
        stop("No se pudo guardar el archivo")
      }
    }
    
    return(ruta)
  }
  
  tryCatch(
    intentar_descarga(url),
    
    error = function(e) {
      
      if (is.null(url_respaldo)) {
        stop(e)
      }
      
      message("URL original no disponible. Usando respaldo oficial.")
      
      intentar_descarga(url_respaldo)
    }
  )
}

# Ejercicio 2: Funciones de lectura

leer_archivo <- function(ruta) {
  
  tabla <- fread(ruta,
                 sep = "auto",
                 dec = "auto")
  
  return(tabla)
}

# Ejercicio 3: Funciones para indicadores

contar_personas_hogares <- function(tabla) {
  tibble(
    Personas = nrow(tabla),
    Hogares = n_distinct(tabla$id_identificacion, na.rm = TRUE)
  )
}



estadisticos_ingresos <- function(tabla) {
  tabla |>
    filter(cae_general %in% c(1, 2, 3)) |>
    summarise(
      Minimo = min(ing_t_p, na.rm = TRUE),
      Maximo = max(ing_t_p, na.rm = TRUE),
      Media = mean(ing_t_p, na.rm = TRUE),
      P10 = quantile(ing_t_p, 0.10, na.rm = TRUE),
      P90 = quantile(ing_t_p, 0.90, na.rm = TRUE)
    )
}

# Ejercicio 4: Funciones para comparar eficiencia
estrategia1 <-
function(bases_comp) {
  map(bases_comp, function(x) {

    ingresos <- x$ing_t_p[
      x$cae_general %in% c(1, 2, 3)
    ]

    media <- mean(ingresos, na.rm = TRUE)
    desv <- sd(ingresos, na.rm = TRUE)

    tibble(
      Media = media,
      DE = desv,
      CV = (desv / media) * 100
    )

  }) |>
    list_rbind(names_to = "Anio") |>
    arrange(Anio)
}
estrategia2 <-
function(bases_comp) {
  bind_rows(bases_comp, .id = "Anio") |>
    filter(cae_general %in% c(1, 2, 3)) |>
    group_by(Anio) |>
    summarise(
      Media = mean(ing_t_p, na.rm = TRUE),
      DE = sd(ing_t_p, na.rm = TRUE),
      CV = (DE / Media) * 100,
      .groups = "drop"
    ) |>
    arrange(Anio)
}
resumen_dt <-
function(tabla) {
  tabla[cae_general %in% c(1, 2, 3), {
    media <- mean(ing_t_p, na.rm = TRUE)
    desv <- sd(ing_t_p, na.rm = TRUE)

    .(
      Media = media,
      DE = desv,
      CV = (desv / media) * 100
    )
  }]
}
estrategia3 <-
function(bases_comp) {
  resultados <- lapply(bases_comp, resumen_dt)

  rbindlist(resultados, idcol = "Anio") |>
    as.data.frame() |>
    as_tibble() |>
    arrange(Anio)
}
estrategia4 <-
function(bases_comp) {
  tabla <- rbindlist(bases_comp, idcol = "Anio")

  resultado <- tabla[cae_general %in% c(1, 2, 3), {
    media <- mean(ing_t_p, na.rm = TRUE)
    desv <- sd(ing_t_p, na.rm = TRUE)

    .(
      Media = media,
      DE = desv,
      CV = (desv / media) * 100
    )
  }, by = Anio]

  resultado |>
    as.data.frame() |>
    as_tibble() |>
    arrange(Anio)
}
