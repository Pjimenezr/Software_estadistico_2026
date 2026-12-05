# Evaluación Unidad 3 - Manejo de Software Estadístico

## Integrantes

- Gonzalo Larrain
- Francisco Rojas

**Carrera:** Ingeniería en Estadística  
**Universidad:** Universidad Católica del Maule  
**Año:** 2026

## Descripción del proyecto

El proyecto tiene como objetivo automatizar la descarga,
lectura y procesamiento de las bases de datos de la Encuesta
Suplementaria de Ingresos (ESI) del INE, correspondientes
al período 2018-2022.

Se construyen indicadores estadísticos y se compara la
eficiencia computacional de cuatro estrategias de
procesamiento utilizando purrr, dplyr y data.table.

## Estructura del proyecto

- `main.R`: archivo principal de ejecución.
- `functions.R`: funciones utilizadas en el procesamiento.
- `informe.Rmd`: código fuente del informe.
- `proyecto.Rproj`: archivo del proyecto de R.
- `README.md`: descripción e instrucciones de ejecución.
- `.gitignore`: archivos y directorios excluidos de Git.
- `data/`: bases de datos descargadas automáticamente.
- `outputs/`: informe final en formato HTML.

## Requisitos

Para ejecutar el proyecto se requiere R y los siguientes
paquetes:

```r
install.packages(c(
  "stringr",
  "purrr",
  "dplyr",
  "readr",
  "data.table",
  "microbenchmark",
  "curl",
  "jsonlite",
  "rmarkdown",
  "knitr"
))
```

También se requiere Pandoc para generar el informe HTML
y conexión a internet para la descarga inicial de las bases.

## Instrucciones de ejecución

1. Clonar o descargar el repositorio.
2. Abrir el proyecto y ubicarse en la carpeta que contiene
   el archivo `main.R`.
3. Instalar los paquetes requeridos.
4. Ejecutar el archivo principal:

```r
source("main.R")
```

5. Para generar el informe final, ejecutar:

```r
rmarkdown::render(
  "informe.Rmd",
  output_dir = "outputs"
)
```

El informe se encontrará en `outputs/informe.html`.

## Consideraciones

- Las bases de datos se descargan automáticamente.
- No se requiere descargar archivos manualmente.
- Se utilizan rutas relativas.
- El enlace no disponible de 2020 se recupera
  automáticamente desde el catálogo del INE.
- Las bases descargadas no se incluyen en el repositorio.
- Los indicadores se calculan sin factores de expansión.
- Los tiempos de ejecución pueden variar según el equipo.

## Fuente de datos

Instituto Nacional de Estadísticas (INE).

Encuesta Suplementaria de Ingresos, 2018-2022.

https://www.ine.gob.cl/estadisticas-por-tema/mercado-laboral/encuesta-suplementaria-de-ingresos