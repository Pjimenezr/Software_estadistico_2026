# Evaluación Final Unidad 3 - IES-224

## Universidad Católica del Maule

**Asignatura:** Manejo de Software Estadístico

**Docente:** Pablo Jiménez Rodríguez

**Integrantes:**

- Franchesca Manriquez
- Pablo Iracheta

## Descripción del proyecto

Análisis de las bases de datos de la Encuesta Suplementaria de Ingresos (ESI) del Instituto Nacional de Estadísticas de Chile, correspondientes al período 2018-2022.

## Requisitos

R, RStudio y los siguientes paquetes:

```r
install.packages(c(
  "stringr",
  "purrr",
  "dplyr",
  "data.table",
  "microbenchmark",
  "rmarkdown",
  "knitr"
))
```

## Estructura del proyecto

- `main.R`: ejecución principal del proyecto.
- `functions.R`: funciones reutilizables.
- `proyecto.Rproj`: proyecto de RStudio.
- `informe.Rmd`: código fuente del informe.
- `outputs/informe.html`: informe final.
- `.gitignore`: exclusión de archivos locales.
- `data/`: directorio local generado automáticamente.

## Instrucciones de ejecución

1. Clonar el repositorio.
2. Abrir el archivo `proyecto.Rproj`.
3. Instalar los paquetes necesarios.
4. Ejecutar en la consola:

```r
source("main.R")
```

## Generación del informe

Con Pandoc disponible, ejecutar:

```r
rmarkdown::render(
  "informe.Rmd",
  output_dir = "outputs"
)
```

## Consideraciones

Las bases de datos se descargan automáticamente desde el sitio oficial del INE y no se almacenan en GitHub.

El vector original de URLs se conserva intacto. Debido al error HTTP 404 del enlace de 2020, se implementó un mecanismo automático de respaldo mediante un enlace alternativo oficial del INE.

Los indicadores se calculan sin factores de expansión.

Los tiempos de ejecución pueden variar según el equipo y las condiciones computacionales.

## Fuente de datos

Instituto Nacional de Estadísticas de Chile.

https://www.ine.gob.cl/
