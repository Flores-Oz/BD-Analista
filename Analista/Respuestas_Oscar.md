# Diagnóstico de análisis de datos — Oscar Flores

Selección prevista: 

Horas semanales: 1

## 1. SQL analítico — ¿Dónde se excedió el presupuesto?

Escribe una consulta en PostgreSQL que entregue una fila por agencia y mes presupuestado, incluso sin pagos. Muestra gasto pagado, presupuesto, desviación en Q (gasto menos presupuesto), ejecución porcentual y variación porcentual del gasto respecto al mes calendario anterior. Añade el ranking mensual de mayor a menor gasto, con puestos compartidos en empates y sin saltos.

Incluye el resultado de noviembre y explica cómo trataste bases en cero, el primer mes y los empates. ¿Qué control detectaría si un JOIN infló los montos?

**Respuesta**

El JOIN que detectaria si se inflo seria el de presupuestos si es que no ponemos una condicion donde el mes se compare con la fecha puede ser que los datos se doblen, con respecto al empate no hay empate en los resultados y los 0 los trate con un IFNULL

## 2. Interpretación — ¿Qué explica el cambio?

Compara octubre con noviembre. ¿Qué agencia aportó más al cambio del gasto total en quetzales? Descompón el cambio de esa agencia por rubro. ¿Coincide la lectura del presupuesto consolidado con la de cada agencia?

Redacta un mensaje para gerencia de hasta 80 palabras con cifras, una limitación y una acción. Si no terminaste SQL, usa las tablas directamente.

**Respuesta**

Fue Xela, en Transportes fue el rubro que aporto ese cambio, Si conincide.

Hacia Gerencia.
Con respecto al tema tratar es sobre el cambio en gastos que se ha podido  visualizar en la Agencia de Xela con respecto a los Transportes este ha tenido un aumento considerable del Mes de Octubre a Noviembre, se debe de revisar el porque de este cambio repentino ya que en Insumos el aumento no ha sido tan considerable y se ha mantenido dentro de un rango esperado mientras que el transporte a aumentado casi el doble, los aumentos estan aun dentro del presupuesto planificado para esos meses mas aun asi se debe tomar la consideracion del porque de este aumento si nos proporcionan la informacion en que rutas o el porque de estos precios en el transporte se agradeciara para tomar una desicion correcta y ampliar el panorama del porque de estos gastos

## 3. Criterio empresarial — ¿Autorizarías el recorte?

La gerencia propone reducir 10 % el presupuesto de transporte de todas las agencias porque subió el gasto total. Decide si respaldarías la medida con los datos disponibles.

Propón otra explicación verificable del cambio. Define un KPI con fórmula, unidad y frecuencia. Indica qué datos pedirías y qué resultado te haría cambiar de decisión.

**Respuesta**

Autorizaria el Recorte del Presupuesto ya que actualmente aun nos mantenemos en cifras aceptables y gastos que no han llegado ni ala mitad del presupuesto planificado para el mes, unicamente con la Agencia de Guatemala y ese presupuesto 0 asginado para Octubre se debe de dar una validacion de que haya sido un caso especial

Reducir 10% del Presupuesto de las Agencias
Objetivo	Reducir el 10 % del Presupuesto.
\[
\text{Presupuesto ajustado}=\text{Presupuesto}-(\text{Presupuesto}\times0.10)
\]
Unidad de medida	quetzales
Meta	Reducir gastos y destinar ese 10% a otras areas
Periodicidad	mensual
Fuente de datos	Tablas,
Dimensiones	Agencia, mes, presupuesto_q.

## 4. Estadística aplicada — ¿Cuál es un precio representativo?

En una muestra independiente, seis comercios publican un mismo modelo a Q195, Q199, Q200, Q200, Q206 y Q1,190. Calcula media y mediana. Elige una referencia para negociar una compra y justifica tu elección.

Explica cómo investigarías el dato más alto y si puedes generalizar a Guatemala. Otro analista afirma que la publicidad causó una baja de precios por observar una correlación de −0.72. ¿Qué objeción plantearías y cómo la investigarías?

**Respuesta**

Media: 365
Mediana: 200

Elegiria el precio entre 195 a 200 como una referencia para negociar la comprar, al no saber que es lo que se intenta comprar me mantendria en ese rango ya que hay 4 comercios que venden ese modelo en ese rango de precio mientras que los de 206 y 1190 se escapan del rango a solo ser 2 comercios que varian su precio

Preguntaria el porque de ese precio al distribuidor que es lo que lo hacen poseer ese precio. Ni idea ahi si no sabriai como refutar.

## 5. Python y Pandas — ¿Qué días se pueden comparar?

Con capturas, prepara en Pandas una comparación diaria entre A y B del paquete individual Atlas de 500 g, con disponibilidad afirmativa y precio válido positivo. Devuelve fecha, precio A, precio B y diferencia en Q (A menos B) solo cuando haya dos ofertas comparables.

Entrega código, resultado y un registro de filas excluidas con su motivo. Explica cómo validaste equivalencias, repeticiones y días sin pareja. Conserva el texto original para auditoría.

**Respuesta**

No sabria como hacerlo

## 6. Excel y Power Query — ¿Cuadra el cierre?

Con gastos y presupuestos, diseña una conciliación actualizable por agencia y mes. Muestra el cierre de noviembre y cómo comprobarías que coincide con la fuente.

Describe pasos concretos de Power Query o usa una tabla dinámica con fórmulas. Incluye una fórmula o transformación exacta y explica qué pasaría al agregar diciembre. Puedes presentar una captura de tu archivo.

**Respuesta**

SELECT p.mes,CONCAT_WS(' ','GASTO',g.agencia), SUM(p.presupuesto_q) AS presupuesto ,SUM(g.monto_q) AS totalgastado, (SUM(p.presupuesto_q) - SUM(g.monto_q)) AS Diferencia
FROM gastos g
JOIN presupuestos p ON g.agencia = p.agencia
WHERE estado = 'Pagado' AND DATE_TRUNC('month' ,g.fecha) = DATE_TRUNC('month',p.mes) 
GROUP BY p.mes, g.agencia
ORDER BY g.agencia;
No sucederia nada ya que lo voy separando por los meses que corresponde

## 7. Modelado dimensional — ¿Qué representa una fila?

Diseña un esquema estrella para el histórico de precios y disponibilidad publicada. Un comercio puede cambiar el título de una publicación y mostrar varias ofertas del mismo producto en un día. Se harán dos capturas diarias.

Indica granularidad, hechos, dimensiones, claves y cardinalidades. ¿Cómo resolverías la identidad del producto entre tiendas y conservarías la categoría histórica? Menciona una agregación que pueda inducir a error.

**Respuesta**

Okay esto si se sale de  mis manos ni idea de como se haria, pero al parecer es una tabla intermedia que une a 4 tablas y guarda el historico de las acciones realizadas pues seria por medio del id del precio y la fecha hora de esa publicacion el ida mostraria que id_Registro, id_producto, fechaHora, idTienda, precioHistorico, usuarioRegistro

## 8. ETL y calidad — ¿Qué pasa si repites un lote?

Un proceso falla después de guardar parte del lote. Mañana recibes el lote completo, una corrección de un precio anterior y un evento atrasado. Describe cómo procesarlos de forma incremental e idempotente.

Define la clave, el tratamiento de correcciones y dos pruebas con condiciones de aceptación. Explica cómo rastrear un valor desde el informe hasta la captura y cómo registrar una falla de acceso a una tienda.

**Respuesta**

Seria por medio del identificador y se haria un update

## 9. Power BI y DAX — ¿Es confiable el total del informe?

Con gastos y presupuestos, explica las relaciones necesarias para filtrar por mes y agencia. Escribe medidas DAX de gasto pagado, presupuesto y ejecución porcentual. Describe el total de noviembre y qué esperas al filtrar únicamente XEL.

Justifica medida frente a columna calculada. Elige un visual para detectar desvíos y describe cómo restringirías y probarías el acceso de un jefe a su agencia mediante RLS. Puedes responder en texto.

**Respuesta**

Nunca he usado medidas DAX, pero el gasto pagado seria por todos aquellos que tengan estado pagado y la sumatoria de todos ellos, la ejecucion porcentual el total_gastado/presupuesto_mes, en noviembre el total gastado son 3400 y si filtro por XEL unicamente me traerian las filas de la agencia XEL.

Unicamnete le tendria habilitado la Lectura para su usuario o el idPuesto si es que establecemos una tabla con los permisos por puesto para no depende que si un Usuario es despedido o renuncie el permiso no queda atado al usuario sino al puesto

## Tiempo y ayudas


## Registro de revisiones
