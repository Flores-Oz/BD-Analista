### Bloque A
- Pregunta 1
La accion que realiza es que primero se dirige a la Tabla Clientes que es donde hemos indicado, luego de ello se es filtrado por el idCliente que es indicado y de ultimo seleccionamos todos los campos ya que esto es lo indicado por el *

- Pregunta 2
Si se conserva la Transferencia, ya que la instruccion depende que las condiciones sean correctas no de la energia electrica ya que la función realizo el commmit, ahora como es preguntado si es interrumpido antes del commit la instruccion es abortada por lo mismo que la transaccion no pudo continuar con su instruccion, que un a instruccion sea aplicada depende si esta es finalizada correctamente. Al recuperar la información veriamos los cambios aplicados a las cuentas con id 1 y 2.

- Pregunta 3
BUFFER POOL, es un espacio donde se es realizado todas las llamadas donde solo se depende de una entrada pero puede ser llamada multiples veces sin necesidad de cerrar y abrir nuevas conexiones. En lo demas no se.

- Pregunta 4
No se, posiblemente un indice clustered es mas propenso a almacenar la informacion en secotre mientras que el INNODB se enfoca solo en uno la consecuiencia de un UUID almacenado como CHAR a uno autoincremental es que este puede llegar a repetirse o no ser ingreado por la instruccion.

### Bloque B
- Pregunta 5
    - Necesito el usuario ya creado
    - Revisar que el usuario por defecto este desactivado
    - Revisar que los usuarios de desarrollo u otrs que tengan acceso esten dividos por permisos correspondientes a su area.

- Pregunta 6
Posiblemente se estan realizando las copias de seguridad o hay procedimientos que esten afectando con el rendimiento o por la situacion que todos estan intentando conectarse al mismo tiempo, esto por ser las 8 am y que empiezan a trabajar de ahi en más no se, de lo unico seguro es que no reiniciaria el servidor.

- Pregunta 7
No se

- Pregunta 8
Session defino que el tamaño del buffeer sea unicamente durante la existencia en que la session siga activa al terminar este regresara a su valor por defecto, al hacerlo global el buffer de esa base tendra ese tamaño hasta que todo sea apagado y el persistente no existe, al reiniciar todo regresara a su estado por defecto

### Bloque C
- Pregunta 9
Uno de los posibles problemas es la colocacion de un inidice fecha y no aprovecharlo ya que como se observa se busca por mes y año, esto invalida el indice que se agrega, en su lugar propondria colocar el indice de sucursal y un indice compuesto de fecha, estado y sucursal y lo comprobaria por medio de un EXPLAIN revisando que los indices se esten aplicando. Con el BETWEEN hacemos uso del indice de fecha.

```sql
SELECT
    idCliente,
    SUM(total) AS totalVentas
FROM ventas
WHERE fechat BETWEEN '2025-10-01' AND '2025-10-31'
  AND estado = 1 AND idSucursal = 15
GROUP BY idCliente
ORDER BY totalVentas DESC
LIMIT 20;
```

- Pregunta 10
No no podria identificar cuanto tiempo se tardara la consulta, mas si identifico que se tardara demasiado ya que esta llendo a traer ALL, ya que no utiliza ningun de las llaves que son detectadas.

- Pregunta 11
A. No lo aprovechara adecuadamente ya que unicamente busca por el Apellido. Es mejor un inidice propio si es que solo se filtrara por el apellido.
B. No lo aprovechara adecuadamente ya que unicamente busca por el Nombre.Es mejor un inidice propio si es que solo se filtrara por el nombre.
C. Lo aprovechara ya que esta utilizando Tanto el apellido como la fecha de Nacimiento
D. Lo aprovechara ya que esta utilizando Tanto el apellido como la nombre
e. Este nisiquiera podra utilizar el indice ya que al utilizar la funcion LIKE inhabilita su uso.

- Pregunta 12
No. Ya que si realmente se utilizaran todas las columnas del WHERE siempre en vez de crear un indice por cada uno es mas conveniente uno compuesto. Sobre la lectura podria ser conveniente ahora sobre la escritura es donde al hacer multiples insert seguidos pdoriamos ver una lentitud ya que al hacer inserts se es creado para cada registro un indice si es que esto se aplicara, en almacenamiento no lo sabria decir y en mantenimiento tampoco.

### Bloque D
- Pregunta 13
No se

- Pregunta 14
Pues no sucederia nada malo hasta cierto punto InnoDB actua por medio de cola asi que aunque son ejecutadas simultanemente una debe de llegar primero y esa es la que se ejecuta, si esto no se aplica se debe de implementar un manejador de colas. 

- Pregunta 15
Verificaria que se esta ejecutando en la transaccion y quien esta realizandola, esto lo verificaria por medio del connection manager, terminaria la conexion si veo que el tiempo no lo amaerita, a que me refiero con ello si es un update a una tabla con multiples registros o algo por el estilo ahora si es una consulta sencilla o un union all mal realizado lo correcto seria cerrar conexion y una posible consecuencia es afectar una transacción critica pero por ello diria que verifico que comando se esta ejecutando.

### Bloque E
- Pregunta 16
Aqui si no se. Colocaria un Servidor Esclavo y otro Master, estos deben de poseer la capacidad de hacer cambios en caliente si es que llegan a fallar, claramente no dejaria el maximo de dos horas ya que es mucho tiempo, realizaria respaldos quincenales y almacenaria los respaldos en un tercer servidor que funcionaria a la vez tambien como otro respaldo unicamnete de lecturas, comprobaria los respaldos no unicmanete generandolos sino haciendo las pruebas en caliente.

- Pregunta 17
Primero que nada no daria permisos de delete a ningun usuario exceptuandome a mi y mucho más si fuera produccion.
Al conservar los logs podriamos realizar consultas intentando averiguar que datos fueron afectados más al no conocer la estructura concreta de las tablas no lo sabria indicar ya que no se si la tabla clientes es solo informacion o posee saldos numeros de deudas o cosas por el estilo, ejecutaria el respaldo en caliente y verificaria que registros fueron las que tuvieron operaciones con los logs

- Pregunta 18
Todas son herramientas que permiten realziar lo mismo hacer backups tanto de estructura como data pero lo que campia son la seguridad al momento de realizar las copias exceptuando el copiar directamente el directorio que seria una mala practica depende de la necesidad que se tenga ahora  la de 2TB claramente utilizaria el Percona XtraBackup al ser una herramienta diseñada para esto, ¿Que condiciones?, ni idea

### Bloque F
- Pregunta 19
No se. Riesgos que el Servidor no este configurado para ello, verificaria que tuviera sus permisos necesarios y que no este unicmanete en lectura, si vuelve afuncionar colocarlo como estaba antes.

- Pregunta 20
No se.

- Pregunta 21
Siempre sera necesario realizar respaldos ya que nada nos asegura que los tres puedan fallar al mismo tiempo es por eso que es necesario las copias y aun con ello por esto mismo si los tres llegaran a fallar necesitariamos una replicacion en la nube o en otro lugar fisico esto con el fin de no disponer de todos los servidores en un mismo lugar. Ya sea por incidentes con desastres naturales o problemas con las instalaciones se debe verificar que la instalacion cumpla con los requerimientos necesarios para su localizacion fisica.

### Bloque G
- Pregunta 22
No sabira los comandos. pero la creacion del usuario seria idientificandolo con su nombre y dandole unicamente acceso a la db_Facturacion, unicamente lectura, restrignido a su IP del equipo de la empresa, Credenciales que sean expiradas pasadas las 48 horas el usuario seguira existiendo como historico y revocar el acceso de conexion

- Pregunta 23
No se. Por medio d eun Script de Python que me realice la copia del dump y que este dentro de una transaccion para verificar que si un dato es mal exportado este se aborte y vuelva a empezar

### Bloque H
- Pregunta 24
Del Minuto 0 al 3 - Diria ya valio BERGA, que todas las hadas informaticas me ayuden, ya luego de ello verificaria la consola del Servidor para revisar si esta me da algun mensaje
Del Minuto 3 al 5 - verificaria cuales el porque hay 495 conexiones em este momento que es lo que estan ejecutando empezaria a cerrar conexiones que consideria innecesarias para ese momento.
Del Minuto 5 al 10 - Si al cerrar conexiones esto aun no mejora  empezaria a verificar que consultas se estan ejecutando si estan de mi lado dentro de una vista o un procedimiento empezaria a optimizarlas lo mas pronto posible
Del Minuto 10 al 15 - Si todo esto no ha solucionado nada, reiniciaria el servidor esto cortaria toda conexion y verificaria que al iniciar que es lo que esta sucediendo que hace que tengamos esos valores en los indicadores, hablaria con gerencia señalando que el aumento de RAM es necesario pero tambien revisar la estructura completa ya que pueden ser cosa de capacidades del servidor y que de momento esto es una solucion no durarera.

OYE PERO DE ESTO NO SE ENCARGARIA EL JEFE DE BASE DE DATOS?

- Pregunta 25
Utilizaria una Estacion DELL PowerEdge R260 e invertiria en mas DISCOS DUROS el cual seria el MASTER y uno R260 como esclavo. Cuanto dinero disponemos?

### Seccion 5
Talvez Febrero o Enero mas seguro Febrero
MySQL, Redis pero yo no he tenido acceso y se tiene pensado algo de Postgresql pero no lo he tocado yo en produccion mas en teoria existe. Y existen otros de monitorio de scripts de Python pero no recuerdo el nombre del programa
Linux y Nube WSA
talvez 2 horas o 1 porque tambiene sta lo de analista
no es problema tengo 100 libre aun en mi maquina y si es necesario elimino cosas
El capitulo 1
He tenido acceso pero solo a lecturas
