# Evaluación Final - IES-224 Manejo de Software Estadístico

Proyecto en R que descarga, lee, resume y compara (en tiempos de ejecución) las bases de la
**Encuesta Suplementaria de Ingresos (ESI) 2018-2022** del INE.

**Integrantes:** Nicole Colina

## Estructura

```
ColinaPáez/
├── main.R
├── functions.R
├── informe.Rmd
├── proyecto.Rproj
├── README.md
├── .gitignore
├── data/
└── outputs/
```

## Cómo ejecutarlo

1. Clonar el repositorio y abrir `proyecto.Rproj` con RStudio.
2. Abrir `main.R` y ejecutarlo completo (`Ctrl + Shift + Enter` o `source("main.R")`).
3. El script instala los paquetes que falten, crea `data/`, descarga las cinco bases,
   calcula las tablas, compara las estrategias y genera `outputs/informe.html`.

La primera ejecución puede demorar, porque descarga las bases desde el INE.

## Variables de la ESI utilizadas

Se definen al inicio de `functions.R`:

| Constante   | Variable            | Uso                                     |
|-------------|---------------------|-----------------------------------------|
| `VAR_HOGAR` | `id_identificacion` | contar hogares                          |
| `VAR_OCUP`  | `ocup_ref`          | identificar ocupados (valor 1)          |
| `VAR_ING`   | `ing_t_d`           | ingreso del trabajo principal           |

## Paquetes

dplyr, purrr, stringr, tibble, data.table, microbenchmark, rmarkdown, knitr.

## URL de la base 2020

La URL de 2020 trae un error intencional y devuelve error 404.
