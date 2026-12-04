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

#
# parte 2
#

ubicar_col <- function(dt, candidatos, regex_pat = NULL) {
  nms <- names(dt)
  nms_low <- str_to_lower(nms)
  cand_low <- str_to_lower(candidatos)
  
  idx <- match(cand_low, nms_low)
  idx <- idx[!is.na(idx)]
  if (length(idx) > 0) return(nms[idx[1]])
  
  if (!is.null(regex_pat)) {
    idx_re <- which(str_detect(nms_low, regex_pat))
    if (length(idx_re) > 0) return(nms[idx_re[1]])
  }
  
  stop("No se encontró columna entre: ", paste(candidatos, collapse = ", "))
}


resumir_personas_hogares <- function(lista_bases, col_hogar = NULL) {
  imap(lista_bases, \(dt, version) {
    dt <- as.data.table(dt)
    var_hog <- if (is.null(col_hogar)) {
      ubicar_col(
        dt,
        candidatos = c("id_identificacion", "hogar", "id_hogar", "folio"),
        regex_pat = "(^|_)(hogar|id_identificacion|folio)($|_)"
      )
    } else {
      col_hogar
    }
    
    tibble::tibble(
      version_encuesta = as.character(version),
      numero_personas = as.integer(nrow(dt)),
      numero_hogares = as.integer(uniqueN(dt[[var_hog]], na.rm = TRUE))
    )
  }) |> purrr::list_rbind()
}


obtener_ingreso_ocupados <- function(dt, col_ocupado = NULL, col_ingreso = NULL) {
  dt <- as.data.table(dt)
  
  var_ocup <- if (is.null(col_ocupado)) {
    ubicar_col(
      dt,
      candidatos = c("ocupado", "cae_general", "activ"),
      regex_pat = "(ocupad|cae_general)"
    )
  } else {
    col_ocupado
  }
  
  var_ing <- if (is.null(col_ingreso)) {
    ubicar_col(
      dt,
      candidatos = c("ing_t_p", "ytrabajocor", "ing_t_tot"),
      regex_pat = "^ing_t_p|trab.*ing|ing.*trab"
    )
  } else {
    col_ingreso
  }
  
  vec_ocup <- dt[[var_ocup]]
  es_ocupado <- if (is.numeric(vec_ocup) || is.integer(vec_ocup)) {
    !is.na(vec_ocup) & vec_ocup == 1
  } else {
    !is.na(vec_ocup) & str_detect(str_to_lower(as.character(vec_ocup)), "ocupad|^1")
  }
  
  ing <- suppressWarnings(as.numeric(dt[[var_ing]]))
  ing[es_ocupado & !is.na(ing) & is.finite(ing)]
}


resumir_ingreso_principal <- function(lista_bases, col_ocupado = NULL, col_ingreso = NULL) {
  imap(lista_bases, \(dt, version) {
    ing <- obtener_ingreso_ocupados(dt, col_ocupado = col_ocupado, col_ingreso = col_ingreso)
    
    if (length(ing) == 0) {
      return(tibble::tibble(
        version_encuesta = as.character(version),
        minimo = NA_real_,
        maximo = NA_real_,
        media = NA_real_,
        p10 = NA_real_,
        p90 = NA_real_
      ))
    }
    
    qs <- quantile(ing, probs = c(0.10, 0.90), names = FALSE)
    
    tibble::tibble(
      version_encuesta = as.character(version),
      minimo = min(ing),
      maximo = max(ing),
      media = mean(ing),
      p10 = qs[1],
      p90 = qs[2]
    )
  }) |> purrr::list_rbind()
}


estrategia_1_purrr <- function(lista_bases) {
  imap(lista_bases, \(dt, version) {
    ing <- obtener_ingreso_ocupados(dt)
    m <- mean(ing)
    s <- sd(ing)
    cv <- if (length(ing) == 0 || is.na(m) || m == 0) NA_real_ else s / m
    
    tibble::tibble(
      version_encuesta = as.character(version),
      media = m,
      sd = s,
      cv = cv
    )
  }) |> purrr::list_rbind()
}


apilar_ingresos <- function(lista_bases) {
  imap(lista_bases, \(dt, version) {
    ing <- obtener_ingreso_ocupados(dt)
    data.table(
      version_encuesta = as.character(version),
      ingreso_principal = ing
    )
  }) |> rbindlist()
}


estrategia_2_dplyr <- function(tabla_df) {
  tabla_df |>
    dplyr::group_by(version_encuesta) |>
    dplyr::summarise(
      media = mean(ingreso_principal, na.rm = TRUE),
      sd = sd(ingreso_principal, na.rm = TRUE),
      cv = dplyr::if_else(media == 0, NA_real_, sd / media),
      .groups = "drop"
    )
}


estrategia_3_dt_lista <- function(lista_bases) {
  imap(lista_bases, \(dt, version) {
    ing <- obtener_ingreso_ocupados(dt)
    dt_x <- data.table(ingreso_principal = ing)
    dt_x[, .(
      version_encuesta = as.character(version),
      media = mean(ingreso_principal),
      sd = sd(ingreso_principal),
      cv = fifelse(
        mean(ingreso_principal) == 0,
        NA_real_,
        sd(ingreso_principal) / mean(ingreso_principal)
      )
    )]
  }) |> rbindlist()
}


estrategia_4_dt_apilada <- function(tabla_dt) {
  tabla_dt[, .(
    media = mean(ingreso_principal, na.rm = TRUE),
    sd = sd(ingreso_principal, na.rm = TRUE),
    cv = fifelse(
      mean(ingreso_principal, na.rm = TRUE) == 0,
      NA_real_,
      sd(ingreso_principal, na.rm = TRUE) / mean(ingreso_principal, na.rm = TRUE)
    )
  ), by = version_encuesta]
}

