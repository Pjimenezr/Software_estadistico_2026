library(stringr)
library(purrr)

## Este codigo es para señalar de donde salieron las funciones ##
source("functions.R")
## URLs que entrego el profesor, aunque una no funciona bien ##
urls <- c("https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2022/esi_2022.csv?sfvrsn=9c939ccc_4&download=true",
          "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2021/esi_2021.csv?sfvrsn=bead03fb_4&download=true",
          "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2020/esi-2020-personas.csv?sfvrsn=66c7160_4&download=true",
          "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2019/esi-2019-personas.csv?sfvrsn=7d8832d9_4&download=true",
          "https://www.ine.gob.cl/docs/default-source/encuesta-suplementaria-de-ingresos/bbdd/csv_esi/2018/esi-2018-personas.csv?sfvrsn=8a269cc6_4&download=true"
)
# Ejercicio 1 (item3.1) #
nombres <- map_chr(urls, extraer_nombre)
nombres
# Ejercicio 3.3 #

## Creamos el directorio ##
dir.create("data", showWarnings = FALSE)
dir.create("outputs", showWarnings = FALSE)
## Antes de descargar las bases de datos debemos modificar el timeout, ya que por el peso de las bases R no quiere trabajar ##
options(timeout=600)
## Descargamos los archivos ##
rutas<-map_chr(urls, descargar_archivo)
rutas
list.files("data")
file.exists(rutas)



# Ejercicio 2 (Ítem 4.2): Carga masiva de bases de datos
archivos_csv <- list.files(path = "data", pattern = "\\.csv$", full.names = TRUE)

# Nombramos cada elemento de la lista con su año para mayor orden
nombres_lista <- stringr::str_extract(basename(archivos_csv), "20\\d{2}")

lista_esi <- archivos_csv |> 
  purrr::set_names(nombres_lista) |> 
  purrr::map(leer_base_esi)



# Ejercicio 3 (Ítems 5.1 y 5.2): Construcción de indicadores

tabla_1_personas_hogares <- construir_tabla_personas_hogares(lista_esi)
tabla_2_ingresos         <- construir_tabla_ingresos(lista_esi)

# Visualizar resultados en consola
print(tabla_1_personas_hogares)
print(tabla_2_ingresos)
