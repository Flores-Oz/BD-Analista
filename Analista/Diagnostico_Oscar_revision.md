# Análisis de datos · Evaluación inicial y primera sesión

**Oscar Flores · 26 de diciembre de 2026 · Caso de práctica con datos ficticios**

En noviembre, XEL excedió su presupuesto por Q600 aunque al consolidar las tres agencias quedaron Q100 disponibles. La decisión de recortar transporte requiere revisar el gasto por rubro, los volúmenes de trabajo y el presupuesto específico de transporte. Las tablas solo contienen presupuesto total por agencia.

## Registro de competencias

Las respuestas del cuaderno y las consultas entregadas en el chat constituyen un único intento. La escala mide la evidencia de esta entrega. El nivel 0 se reserva para desconocimiento declarado. Una herramienta que no se demostró queda pendiente. El nivel 1 indica comprensión conceptual parcial, el 2 resolución con guía, el 3 autonomía, el 4 justificación de alternativas y el 5 diseño y comunicación de una solución completa.

| Competencia | Nivel inicial | Evidencia y próxima prueba |
|---|---|---|
| SQL analítico | 2/5 | Filtras estados, agrupas y usas NULLIF. Identificaste como consultada la solución con LAG. Falta construir un cierre único que cuadre con ambas fuentes. |
| Interpretación | 1/5 | Identificaste la agencia. Descompón el cambio en Q y comprueba cada afirmación antes de informar. |
| Criterio empresarial | 1/5 | Detectaste el caso de GUA con presupuesto cero. Falta vincular un indicador de eficiencia con una decisión verificable. |
| Estadística | 2/5 | Media, mediana y recuento del rango correctos. Falta explicar sensibilidad a extremos, muestreo y causalidad. |
| Pandas para este caso | 0/5 | Declaraste que no sabías resolver la comparación. Tu experiencia previa con Python no se califica aquí. |
| Excel y Power Query | Pendiente | La respuesta fue SQL. Para ubicarte necesito una transformación o una fórmula reproducible en Excel. |
| Modelado dimensional | 1/5 | Propusiste producto, tienda, instante y precio. Falta distinguir publicación, oferta, captura y producto canónico. |
| ETL y calidad | 1/5 | Reconoces el identificador y la actualización. Prueba reintentos, correcciones y eventos tardíos. |
| Power BI | 1/5 | Entiendes el filtro por agencia y la razón de ejecución. DAX parte de nivel 0 según tu respuesta. Falta demostrar el total y la seguridad por fila. |

**Diagnóstico provisional.** Tu punto más sólido es construir consultas parciales. La prioridad es verificar el resultado antes de usarlo en una decisión. Todavía no hay evidencia de nivel 3 en un caso completo. No asigno un promedio global con áreas sin demostrar.

## Sesión 1 · Qué representa cada fila

**Objetivo.** Poder probar que agregar un pago cambia el gasto y conserva el presupuesto.

Un registro de gastos representa un documento. Un registro de presupuestos representa una agencia durante un mes. El informe pide una fila por agencia y mes. Escribe esas tres definiciones antes de programar el reporte.

### La prueba que faltaba

El resultado intermedio del JOIN de XEL en noviembre es el siguiente.

| Documento | Rubro | Gasto | Presupuesto que aparece en la fila |
|---|---|---:|---:|
| 15 | Transporte | Q2,200 | Q2,800 |
| 16 | Insumos | Q700 | Q2,800 |
| 17 | Insumos | Q500 | Q2,800 |

Sumar los tres pagos da Q3,400. Sumar la última columna da Q8,400 porque la unión repite una sola asignación. El error cambia el signo de la decisión. Con la resta de tu consulta parece que quedan Q5,000, pero hay un exceso de Q600.

Tu consulta de ejecución ofrece una pista muy útil. Muestra Q8,400 con SUM(p.presupuesto_q) y calcula 121.43 % con p.presupuesto_q sin sumar. Si divides Q3,400 entre Q8,400 obtienes 40.48 %. Las columnas de una misma fila se contradicen.

### Revisión de tus consultas

| Intento | Qué conservar y qué corregir |
|---|---|
| Total pagado | Q16,100 es correcto para los tres meses juntos. Agrupa por mes y agencia para el informe. |
| Presupuesto asignado | Para el total por agencia basta presupuestos. Al unir solo por agencia obtuviste Q53,200 para XEL en lugar de Q7,600. También cruzaste meses diferentes. |
| Desviación | El ejercicio define gasto − presupuesto en Q. La resta inversa expresa saldo. Una división mide otra cosa. |
| Ejecución | Conserva 100.0 y NULLIF. Usa el mismo presupuesto en la columna y el denominador. NULLIF(x,0) devuelve NULL si x es cero. COALESCE(gasto,0) convierte la ausencia de pagos en cero. |
| Variación | La fórmula con LAG es correcta para meses consecutivos. La fila anterior podría pertenecer a otro mes si hay huecos. Verifica la fecha y conserva el primer mes con variación NULL. |
| Ranking | ORDER BY organiza la salida. DENSE_RANK() OVER (PARTITION BY mes ORDER BY gastado DESC) asigna números sin saltos. Ordena por agencia fuera de la ventana para conservar empates. |
| Sin pagos | Buscar Pendiente devuelve documentos. TOT tiene un pendiente en noviembre y también pagos. Parte del presupuesto y usa LEFT JOIN contra pagos ya agrupados. GUA en septiembre debe figurar con gasto cero. |
| Presupuesto cero | Faltó declarar el alias en FROM presupuestos AS p. Hay dos filas, GUA en septiembre y octubre. En octubre hubo Q1,700 de gasto sin asignación. |
| Pendientes o anulados | El filtro IN es adecuado para revisar excepciones. Déjalas fuera del gasto pagado. |

No uses SUM(DISTINCT monto_q) para corregir una unión. Los documentos 13 y 14 de GUA son pagos diferentes de Q850. Los dos cuentan. Tampoco deduzcas la identidad de dos presupuestos a partir de su importe.

### Solución y controles

Abre el archivo SQL adjunto en una pestaña nueva de pgAdmin. Ejecuta el archivo completo. La sección 4 contiene la consulta de referencia. Los objetos son temporales y se conservan en la misma conexión. El último bloque revierte sus datos de prueba.

1. Agrupa los pagos por agencia y mes antes de unir. Exige un único presupuesto por esa clave.
2. Conserva cada fila presupuestada. Reporta aparte pagos sin fila de presupuesto. Una asignación explícita de Q0 es distinta de la ausencia del registro.
3. Calcula las ventanas sobre todo el historial. Filtra noviembre en la consulta exterior.
4. Contrasta el gasto y presupuesto de cada clave con las dos fuentes por separado. La sección 5 debe devolver cero excepciones. Un total correcto puede ocultar dos errores compensados.
5. Deben aparecer nueve claves. El presupuesto suma Q15,100 y el gasto Q16,100. El ensayo adicional produce puestos 1, 1 y 2 y una variación indefinida cuando falta enero.

**Rendimiento.** Proponías índices por agencia y otro por fecha y monto. El índice único de presupuestos por (agencia, mes) protege la regla de negocio. Para informes que consulten un intervalo reducido, prueba en una copia con volumen representativo un índice parcial en gastos (fecha, agencia) INCLUDE (monto_q) WHERE estado = 'Pagado'. Filtra con límites sobre fecha. Si predomina la búsqueda de una agencia, compara el orden inverso de columnas. Para todo el historial puede convenir un recorrido secuencial. Compara filas estimadas y reales, tiempo y lecturas con EXPLAIN (ANALYZE, BUFFERS). La muestra de 23 documentos no permite afirmar qué alternativa será más rápida.

## Interpretación y decisión

| Agencia | Pagado octubre | Pagado noviembre | Cambio | Presupuesto noviembre | Desviación noviembre | Ejecución noviembre |
|---|---:|---:|---:|---:|---:|---:|
| XEL | Q2,500 | Q3,400 | +Q900 | Q2,800 | +Q600 | 121.43 % |
| TOT | Q1,800 | Q1,500 | −Q300 | Q1,900 | −Q400 | 78.95 % |
| GUA | Q1,700 | Q1,700 | Q0 | Q2,000 | −Q300 | 85.00 % |
| Total | Q6,000 | Q6,600 | +Q600 | Q6,700 | −Q100 | 98.51 % |

La variación mensual es (gasto actual − anterior) / anterior × 100. XEL subió 36 %, TOT bajó 16.67 % y GUA quedó igual. El gasto total aumentó 10 %. La ejecución consolidada bajó de 133.33 % a 98.51 % porque el presupuesto pasó de Q4,500 a Q6,700. En octubre GUA carecía de asignación positiva y registró pagos, mientras XEL ejecutó 100 % y TOT 90 %.

**XEL.** Insumos pasó de Q600 a Q1,200, un aumento de Q600 o 100 %. Transporte pasó de Q1,900 a Q2,200, un aumento de Q300 o 15.79 %. Insumos explica dos tercios del aumento local. El aporte de XEL al cambio neto global es 150 % porque TOT compensó Q300. Si el cambio neto fuese cero, este cociente quedaría indefinido.

**Las tres agencias.** Transporte aumentó Q700 en conjunto. GUA aportó +Q750, XEL +Q300 y TOT −Q350. Insumos bajó Q100 en conjunto. Cambiar el alcance de la pregunta cambia el rubro que más explica el incremento.

### Mensaje modelo para gerencia

> En noviembre pagamos Q6,600, Q600 más que en octubre. Xela aumentó Q900, de los cuales Q600 corresponden a insumos y Q300 a transporte. Totonicapán compensó Q300. Aunque el gasto consolidado quedó Q100 por debajo del presupuesto, Xela se excedió en Q600. Solicito revisar cantidades y precios unitarios de insumos antes de decidir recortes. Los registros disponibles solo muestran montos.

Tu mensaje identificó una acción, pero superó las 80 palabras y presentó un rango esperado sin base histórica. Una recomendación debe distinguir el cambio observado de la explicación todavía pendiente.

### El recorte del 10 %

Multiplicar el presupuesto por 0.90 calcula una asignación propuesta. Para medir eficiencia usaría **costo de transporte por entrega completada**, en Q por entrega, cada mes y por agencia. Dividiría el gasto de transporte atribuible por las entregas completadas del mismo período. Si no hay entregas, reportaría el indicador como indefinido.

Pediría presupuesto por rubro, rutas, kilómetros, viajes, entregas, tarifas y puntualidad. El aumento podría deberse a más entregas o a recorridos más largos. Compararía rutas equivalentes. Solo respaldaría un recorte focalizado si cotizaciones o un piloto demuestran al menos 10 % de ahorro frente al presupuesto de transporte sin deteriorar el servicio. Ese umbral es un criterio propuesto para el caso.

## Estadística aplicada

La suma es Q2,190. La media es Q365 y la mediana Q200. Cuatro ofertas están entre Q195 y Q200. Tu rango para negociar es defendible. La mediana conserva el centro de las observaciones ante un extremo. Q206 merece seguir en la muestra.

Comprueba modelo exacto, cantidad por paquete, garantía, moneda, envío y fecha antes de apartar Q1,190. Como análisis de sensibilidad, sin ese valor la media sería Q200. No hay base para eliminarlo solo por su tamaño ni para generalizar seis comercios a todo el país sin conocer su selección.

Una correlación de −0.72 indica asociación lineal inversa en la muestra. Las promociones pueden elevar la publicidad y reducir precios simultáneamente. También es posible que se anuncien productos cuyo precio ya bajó. Para evaluar causalidad compara una campaña asignada aleatoriamente entre grupos equivalentes si es viable. Si usas datos observacionales, verifica tendencias previas, estacionalidad, promociones y posibles diferencias entre grupos. Informa las limitaciones.

## Python y Pandas

Guarda capturas.csv del diagnóstico junto al notebook. El código conserva el texto original y asigna un primer motivo de exclusión a cada fila descartada. La lista de equivalencias es deliberadamente limitada a esta muestra.

```python
import pandas as pd

# El CSV del diagnóstico se guarda en la carpeta de trabajo.
df = pd.read_csv("capturas.csv", dtype="string", keep_default_na=False)
df["fecha"] = pd.to_datetime(df["fecha"], format="%Y-%m-%d")
df["precio"] = pd.to_numeric(
    df["precio_raw"].str.replace("Q", "", regex=False)
                    .str.replace(",", ".", regex=False),
    errors="coerce"
)
titulo = df["titulo"].str.lower().str.strip()
df["motivo"] = ""

def excluir(condicion, motivo):
    df.loc[condicion & df["motivo"].eq(""), "motivo"] = motivo

# En esta muestra los reintentos tienen el mismo contenido. Si cambia
# el contenido de un evento, la regla de versiones debe resolverlo antes.
excluir(df.duplicated("evento"), "reintento")
excluir(~titulo.isin(["atlas_500g", "atlas_0.5kg"]), "otra presentación")
excluir(df["disponible"].ne("si"), "sin disponibilidad")
excluir(df["precio"].isna(), "precio ilegible")
excluir(df["precio"].le(0), "precio no positivo")

validas = df.loc[df["motivo"].eq("")]
# pivot obliga a resolver antes cualquier oferta múltiple por día y tienda.
pares = (validas.pivot(index="fecha", columns="tienda", values="precio")
                .reindex(columns=["A", "B"]).dropna())
pares["diferencia_q"] = pares["A"] - pares["B"]
excluir(~df["fecha"].isin(pares.index), "sin pareja comparable")
excluidas = df.loc[df["motivo"].ne("")]
print(pares)
print(excluidas[["fila", "evento", "titulo", "precio_raw", "motivo"]])
assert len(excluidas) + 2 * len(pares) == len(df)
```

El 1 de noviembre se comparan Q25 y Q23, y el 6 de noviembre Q24 y Q22. La diferencia A − B es Q2 ambos días. Se utilizan cuatro filas y se explican las nueve exclusiones. Con dos días comparables no se puede afirmar que una tienda siempre sea más barata.

## Excel y Power Query

1. Importa ambos CSV mediante Datos → Obtener datos. Asigna tipos de fecha a fecha y mes, e importes numéricos. Conserva las consultas de origen.
2. Crea una referencia de gastos. Filtra Pagado y agrega una columna mes con la expresión M `Date.StartOfMonth([fecha])`. Agrupa por agencia y mes, sumando monto_q como gastado.
3. Comprueba la unicidad de (agencia, mes) en presupuestos mediante un recuento por grupo. Revisa los grupos distintos de uno. Desde presupuestos combina por esas dos columnas, en el mismo orden, con unión externa izquierda. Expande gastado y reemplaza sus nulos por cero.
4. Crea la columna de ejecución con `if [presupuesto_q] = 0 then null else [gastado] / [presupuesto_q]`. Dale formato de porcentaje. Carga el cierre como tabla.
5. En Excel, con las tablas originales llamadas Gastos y Presupuestos, coloca el código de agencia en A2 y el primer día del mes en B2. Comprueba el gasto directamente en la fuente con la fórmula siguiente. Ajusta el separador a tu configuración regional.

```excel
=SUMAR.SI.CONJUNTO(Gastos[monto_q];Gastos[agencia];A2;Gastos[estado];"Pagado";Gastos[fecha];">="&B2;Gastos[fecha];"<"&FECHA.MES(B2;1))
```

Compara ese resultado con el cierre y repite la validación para el presupuesto con `=SUMAR.SI.CONJUNTO(Presupuestos[presupuesto_q];Presupuestos[agencia];A2;Presupuestos[mes];B2)`. Al ampliar los orígenes con diciembre y actualizar todo, verifica que noviembre siga en Q6,600 y Q6,700. Una combinación antiizquierda desde los pagos agrupados a presupuestos detectará gastos sin fila presupuestaria.

## Modelo de precios y ETL

**Grano.** Una fila de FactObservacion representa una oferta concreta de una publicación de una tienda en un instante de captura. Guarda precio, moneda, disponibilidad anunciada, identificador de evento y referencia al lote RAW. Las dimensiones Producto, Tienda, Oferta y Fecha se relacionan de uno a muchos con los hechos. Conserva el instante con zona horaria. El ID de fila por sí solo no evita duplicados.

**Identidad.** Una tabla de equivalencias vincula los identificadores locales de oferta con el producto canónico. Verifica GTIN cuando exista, marca, modelo, cantidad, unidad y presentación. Conserva el título observado. Para historial de categorías, usa una dimensión de producto tipo 2 con clave sustituta y vigencias sin solapamiento. Cada observación apunta a la versión vigente en su fecha. Sumar precios de capturas carece de significado comercial y promediar observaciones puede dar más peso a la tienda con más capturas.

**Reproceso.** Registra lote, origen, instante, estado y referencia al contenido original. Usa (fuente, evento) si el origen conserva el evento en reintentos. Si se genera localmente, conserva una clave estable para la oferta y el turno de captura. Guarda las versiones de las correcciones. En una transacción inserta eventos nuevos y actualiza la proyección vigente solo si llega una versión posterior. Avanza la marca de carga después de confirmar la transacción. Relee una ventana solapada y reconcilia eventos tardíos más antiguos.

**Criterios de aceptación.** Repetir un lote idéntico deja sin cambios el número de hechos y sus importes. Reenviar una corrección y después una versión antigua conserva el valor corregido y sus dos versiones históricas. Un evento tardío modifica la fecha observada y no la de recepción. Desde el informe debe poder llegarse al hecho, al evento y al registro RAW. Un fallo de acceso registra estado desconocido y error operativo. No lo conviertas en producto agotado.

## Power BI

Crea DimMes con un registro por primer día del mes y DimAgencia con un registro por código. Relaciona cada dimensión con Gastos y Presupuestos mediante relaciones 1 a muchos de dirección simple. Agrega en Gastos el mes que corresponde a fecha. Usa los campos de las dimensiones para segmentar las dos tablas. Define cada medida por separado.

```dax
Gasto pagado =
COALESCE(CALCULATE(SUM(Gastos[monto_q]), Gastos[estado] = "Pagado"), 0)

Presupuesto = SUM(Presupuestos[presupuesto_q])

Ejecución = DIVIDE([Gasto pagado], [Presupuesto])

Desviación Q = [Gasto pagado] - [Presupuesto]
```

Formatea Ejecución como porcentaje. El total se recalcula con los importes filtrados. Noviembre debe mostrar Q6,600 y 98.51 %. Al seleccionar XEL debe mostrar Q3,400 y 121.43 %. Usa una matriz por agencia y mes con resaltado de desviaciones positivas. Una medida responde al filtro del informe. Una columna calculada almacena un valor por fila.

Para probar RLS, define un rol de práctica con `DimAgencia[agencia] = "XEL"`. Usa Ver como y comprueba que el total, el detalle y las exportaciones solo incluyan XEL. Prueba otro usuario sin esa autorización. En operación, mantén una asignación de identidad a agencias permitidas, vinculada al puesto si corresponde. El permiso de lectura por sí solo no limita las filas.

## Ruta personalizada de 60 días

**Meta de estudio.** Una hora diaria para análisis de datos. El día 1 comienza con la práctica posterior al diagnóstico. La fecha de selección sigue pendiente.

**Carga prevista.** Durante las primeras ocho semanas hay seis sesiones principales y un día flexible por semana. Los últimos cuatro días se dedican a la selección. El plan incluye 52 horas de trabajo principal y hasta 8 horas flexibles. Si algún día solo dispones de 20 minutos, intenta una parte del ejercicio, anota dónde te quedaste y retómalo en el día flexible. Si vas al día, puedes descansar o practicar una entrevista. No hace falta duplicar la sesión del día siguiente.

### Cómo usar una hora

| Minutos | Actividad |
|---|---|
| 0–10 | Repasa un concepto y escribe qué resultado esperas antes de ejecutar el código. |
| 10–45 | Resuelve el problema de forma independiente. Registra las ayudas que necesites. |
| 45–55 | Contrasta el resultado con la fuente y prueba un caso límite. |
| 55–60 | Redacta una conclusión para gerencia y una pregunta que aún tengas. |

### Primera semana · Evitar la duplicación de presupuestos

| Día | Práctica | Evidencia |
|---|---|---|
| 1 | Resuelve el ejercicio de Q100 del final de esta guía. Predice primero y comprueba después. | Cifras de XEL y del consolidado, consulta y recomendación. |
| 2 | Muestra el detalle de XEL antes de agrupar. Identifica la clave de cada tabla y la del informe. | Explicación de por qué un mismo presupuesto se repite. |
| 3 | Reconstruye el cierre mensual desde cero. Conserva las agencias sin pagos. | Una fila por agencia y mes, incluida GUA en septiembre. |
| 4 | Verifica los dos totales por separado. Simula un pago sin presupuesto en una transacción que luego reviertas. | Consulta que identifique la excepción y explique su impacto. |
| 5 | Calcula desviación en Q, ejecución y variación mensual. | Tres indicadores con unidades y tratamiento de ceros. |
| 6 | Defiende el caso ante gerencia sin mirar la solución. | Mensaje de hasta 80 palabras y respuesta a la pregunta de entrevista. |
| 7 | Día flexible. Recupera lo pendiente o descansa. | Registra la habilidad que debes volver a probar. |

### Semanas 2 a 8 y evaluación final

Cada fila semanal propone seis prácticas de una hora, en el orden indicado. Los días 14, 21, 28, 35, 42, 49 y 56 son flexibles.

| Días | Secuencia de prácticas | Evidencia para avanzar |
|---|---|---|
| 8–14 | CTE, LAG, meses faltantes, DENSE_RANK, controles de empates y primera entrevista. | Consulta única y defensa de cinco minutos. |
| 15–21 | Importación en Excel, tipos de datos, Power Query, combinación, tabla dinámica y actualización de diciembre. | Cierre actualizable que conserve los totales de noviembre. |
| 22–28 | Dimensiones, relaciones, medidas DAX, contexto de filtro, matriz y prueba de RLS. | Informe que concilie la agencia seleccionada y el consolidado. |
| 29–35 | Media y mediana, dispersión, valores atípicos, sesgos, causalidad y comunicación. | Recomendación de compra con evidencia, límites y próxima acción. |
| 36–42 | Lectura con Pandas, precios, presentaciones, duplicados, comparación diaria y exclusiones. | Notebook reproducible con dos días comparables y registro de descartes. |
| 43–49 | Granularidad, esquema estrella, historial, carga incremental, reintento y segunda entrevista. | Modelo de precios y prueba de que reprocesar conserva los totales. |
| 50–56 | Selección de fuentes, captura RAW, validación, carga a PostgreSQL, tablero y demostración. | Prototipo acotado con cobertura y trazabilidad. Usa las muestras si no hay fuentes autorizadas. |
| 57–60 | Día 57, caso nuevo. Día 58, revisión de errores. Día 59, defensa del portafolio. Día 60, entrevista y reevaluación. | Compara cada competencia con el diagnóstico inicial y registra qué resolviste sin ayuda. |

**Trabajo compartido con DBA.** En los días 3 y 8 puedes reutilizar la misma consulta. En análisis valida importes y número de filas. En tu práctica de DBA revisa el plan de ejecución, las estimaciones y las lecturas. Conserva ambas evidencias junto a la consulta.

**Si adelantan la selección**, prioriza el cierre en SQL, su conciliación en Excel, las medidas de Power BI y la defensa de una decisión con cifras. Reserva la inferencia avanzada, los modelos predictivos, dbt, DuckDB y la orquestación compleja para una etapa posterior.

### Entregables del proyecto de inteligencia de precios

El alcance académico sigue sujeto a aprobación. El prototipo usa Python, PostgreSQL, Pandas y Power BI.

1. **Alcance y adquisición.** Una categoría y dos fuentes de prueba. Entrega un diccionario, una matriz de permisos y una muestra RAW. Mantén las capturas ficticias mientras no estén confirmadas las condiciones de acceso y frecuencia.
2. **Preparación.** Entrega equivalencias de productos, exclusiones con motivos y pruebas para unidades, paquetes y disponibilidad. Informa la cobertura de comparaciones.
3. **Persistencia.** Conserva publicaciones, ofertas y eventos en PostgreSQL. Entrega un modelo estrella, un procedimiento incremental y una prueba de reintento y corrección.
4. **Análisis.** Entrega una página de Power BI con precios publicados comparables, diferencia, fechas y cobertura. Documenta qué significa cada indicador y sus límites. Adjunta una conclusión ejecutiva y una demostración reproducible. Las ventas, la demanda y el margen requieren fuentes adicionales.

### Lecturas en el orden del plan

- PostgreSQL · [Uniones y agrupaciones](https://www.postgresql.org/docs/current/queries-table-expressions.html) y [funciones de ventana](https://www.postgresql.org/docs/current/tutorial-window.html).
- Microsoft Learn · [Combinación de consultas](https://learn.microsoft.com/es-es/power-query/merge-queries-overview), [esquema estrella](https://learn.microsoft.com/es-es/power-bi/guidance/star-schema), [RLS](https://learn.microsoft.com/es-es/fabric/security/service-admin-row-level-security) y [guía PL-300](https://learn.microsoft.com/es-es/credentials/certifications/resources/study-guides/pl-300).
- OpenStax · [Introductory Statistics 2e](https://openstax.org/details/books/introductory-statistics-2e). Prioriza estadística descriptiva, muestreo y correlación.
- Pandas · [Combinación y unión de datos](https://pandas.pydata.org/docs/user_guide/merging.html).
- Ralph Kimball y Margy Ross · *The Data Warehouse Toolkit*, tercera edición. Empieza por granularidad, tablas de hechos y dimensiones de cambio lento.

## Ejercicio de recuperación · Sin solución

Supón que llega un documento nuevo de XEL por Q100 de insumos pagados el 30 de noviembre de 2026. El presupuesto se mantiene. Antes de ejecutar SQL, predice el gasto, la desviación y la ejecución de XEL y del consolidado. Explica si cambia tu recomendación. Después compruébalo con la vista del laboratorio.

```sql
BEGIN;
INSERT INTO pg_temp.gastos VALUES
    (27, DATE '2026-11-30', 'XEL', 'Insumos', 'Pagado', 100);
-- Escribe aquí tus consultas de comprobación.
ROLLBACK;
```

**Pregunta de entrevista.** Si todos los documentos tienen un ID único y el JOIN usa agencia y mes correctamente, ¿cómo demostrarías que el presupuesto aún puede estar inflado?

**Próximo registro.** Anota la fecha, tu predicción, el resultado, los controles, las ayudas utilizadas y una recomendación breve. La siguiente evaluación distinguirá lo que ya puedes resolver solo de lo que todavía requiere guía.
