**¿Cuál estrategia es más eficiente y por qué?**

La estrategia mas efeciente fue el uso de tablas apiladas mediente data.table, esto se debe a que la mediana fue igual a 31.62 milisegundos y una media de 31.35 milisegundos.

Esta estrategia mostró los tiempos de ejecución centrales más bajos, lo que podría estar relacionado con la optimización (en tiempo) que ofrece este paquete para las operaciones de agrupación y procesamiento de datos.

**¿Existen diferencias relevantes entre dplyr y data.table?**

Al comparar las estrategias de tablas apiladas, dplyr obtuvo una mediana de 31,78 milisegundos, mientras que data.table logró 31,62 milisegundos. La diferencia fue de unos 0,16 milisegundos, por lo que no se aprecian diferencias relevantes en la práctica.

**¿Utilizar map o apilar las tablas genera diferencias notorias en los tiempos de ejecución?**

Los resultados demuestran que el trabajo con tablas apiladas presentó menores tiempos de ejecución. En purrr y dplyr, la mediana bajo de 38,24 a 31,78 milisegundos, mientras que con "data.table" bajo de 34,93 a 31,62 milisegundos.

En este experimento, por lo tanto, el uso de las tablas resultó más eficiente, aunque las diferencias fueron moderadas.
