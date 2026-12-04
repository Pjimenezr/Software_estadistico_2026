Parte 1 — functions.R (Mitad 1, Joaco):
Sirve para agrupar las funciones reutilizables que extraen nombres de archivo, descargan las bases de la ESI y leen los archivos CSV. Funciona usando expresiones regulares con stringr para obtener el nombre del archivo desde cada URL, descargando los archivos a la carpeta data/ con rutas relativas sin modificar el vector original de URLs, y leyendo las tablas con data.table::fread().

Parte 2 — functions.R (Mitad 2, Tobal):
Sirve para definir las funciones que construyen las tablas resumen y calculan los indicadores del ingreso del trabajo principal bajo cuatro estrategias distintas. Funciona ubicando columnas de manera flexible, contabilizando personas y hogares únicos por versión de encuesta, filtrando personas ocupadas para calcular mínimo, máximo, media, percentil 10 y percentil 90 sin factores de expansión, y calculando media, desviación estándar y coeficiente de variación con purrr, dplyr y data.table.

Parte 3 — main.R (Ejercicio 1, Joaco):
Sirve para cargar los paquetes del script principal, crear las carpetas locales necesarias y ejecutar la descarga automatizada de las bases. Funciona cargando functions.R, creando las carpetas data/ y outputs/ si no existen, extrayendo los nombres de archivo con map_chr() y descargando las bases con walk2().

Parte 4 — main.R (Ejercicio 2, Tobal):
Sirve para importar las bases descargadas desde data/ y reunirlas en una lista identificada por año. Funciona comprobando qué archivos existen en data/, aplicando leer_base() mediante purrr::map() para formar una lista de tablas y asignando el año como nombre de cada elemento.

Parte 5 — main.R (Ejercicio 3, Joaco):
Sirve para construir y mostrar por consola las dos tablas resumen solicitadas para cada versión de la encuesta. Funciona ejecutando resumir_personas_hogares() y resumir_ingreso_principal() sobre la lista de bases cargadas e imprimiendo ambos resultados.

Parte 6 — main.R (Ejercicio 4, Tobal):
Sirve para verificar la equivalencia de resultados y comparar los tiempos de ejecución de las cuatro estrategias, guardando los objetos para el informe. Funciona preparando los datos apilados en data.table y tibble, ejecutando las cuatro estrategias, midiendo los tiempos con microbenchmark en varias iteraciones y guardando los resultados en outputs/resultados.rds.