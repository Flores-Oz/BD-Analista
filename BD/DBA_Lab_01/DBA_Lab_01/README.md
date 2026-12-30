# Database Infrastructure & Reliability Lab
## Entrega inicial · Una instancia aislada
Usa Docker Desktop con contenedores Linux o Docker Engine y el complemento Compose v2, Python 3.9+ y una carpeta privada. Los comandos se ejecutan desde la carpeta que contiene compose.yaml. En Windows usa PowerShell. En Linux sustituye python por python3 y Get-Content .clave-local por cat .clave-local. No necesitas instalar el cliente MySQL en tu sistema.

### 1. Inicializa
```powershell
docker version
docker compose version
python preparar.py
docker compose config --quiet
docker compose up -d
docker compose ps
```
Si Windows usa el lanzador de Python, ejecuta py -3 preparar.py. Espera a que db muestre healthy. La primera descarga e inicialización pueden tardar varios minutos. Si hay errores, revisa localmente docker compose logs --tail 40 db. No compartas credenciales, archivos .env, direcciones privadas ni registros sin revisar. El chequeo solo verifica que el servicio responde. Confirma la carga con el conteo en SQL.

### 2. Entra en la instancia del laboratorio
Lee la clave solo en una terminal privada, antes de grabar capturas. El cliente te pedirá pegarla tras -p.
```powershell
Get-Content .clave-local
docker compose exec db mysql -u root -p academia_dba
```
Este root solo se usa dentro del contenedor de práctica. No se publican puertos. La red es interna. La clave es local, se usa al inicializar la base y no cambia al reiniciar. El volumen de Docker persiste, por lo que debes conservar el archivo local de manera privada mientras uses este laboratorio. No reutilices el directorio ni el nombre de proyecto en otra instalación existente. Si falta la clave con el volumen ya creado, no generes otra esperando que sustituya la anterior.

### 3. Investiga
Abre sql/dia01.sql en tu editor. Pega los comandos por bloques en mysql>. Los archivos de init se ejecutan automáticamente solo con el volumen nuevo. Verifica que hay 100 000 clientes ficticios. Escribe predicciones antes de ver los planes A, B y C. Ejecuta cada SELECT de prueba, comprueba que devuelve el mismo cliente y mide con EXPLAIN ANALYZE. Si el motor resuelve una consulta constante antes de ejecutar, anota el mensaje literal. No fuerces una interpretación. Repite C, compara los contadores antes y después y completa evidencias/dia01.md. Una única ejecución no establece un benchmark. La tabla ventas contiene siete filas para probar límites de fechas en una sesión posterior.

### 4. Cierra
Sal con exit y en la terminal ejecuta docker compose stop. Para retomar, usa docker compose start y vuelve al paso 2. No borres el volumen. No se necesitan operaciones destructivas en esta sesión.

### Reproducibilidad
La etiqueta mysql:8.4 sigue la serie LTS. Registra SELECT VERSION(), @@version_comment y, desde terminal, docker image inspect mysql:8.4 --format '{{index .RepoDigests 0}}'. Usa el mismo digest para comparar resultados. La ejecución inicial solo requiere una instancia. No se han configurado réplicas, respaldos ni alta disponibilidad. Antes de subir el proyecto a GitHub revisa git status y los archivos preparados. Publica solo datos ficticios, mediciones revisadas y scripts sin secretos.

Referencias
- https://hub.docker.com/_/mysql
- https://docs.docker.com/compose/how-tos/use-secrets/
- https://dev.mysql.com/doc/refman/8.4/en/explain.html
