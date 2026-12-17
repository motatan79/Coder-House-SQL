# Proyecto Capstone SQL — Análisis de ventas y comportamiento de clientes

**Curso:** SQL — Coderhouse  
**Autor:** Moisés Pirela  
**Versión:** 1.0  
**Base de datos:** `capstone_project`  
**Motor de base de datos:** PostgreSQL

---

## 1. Descripción del proyecto

El presente proyecto consiste en el diseño, creación e implementación de una base de datos relacional utilizando PostgreSQL, orientada al almacenamiento y análisis de información comercial.

La solución contempla la creación de tablas para administrar información de clientes, productos, categorías y ventas, estableciendo relaciones mediante claves primarias y foráneas, además de restricciones para garantizar la integridad de los datos.

A partir de esta estructura se desarrollan consultas SQL orientadas al análisis del comportamiento de compra de los clientes y del rendimiento comercial de las categorías de productos.

El objetivo es transformar los datos operacionales en información útil para identificar oportunidades comerciales, mejorar las estrategias de marketing, fortalecer la fidelización de clientes y apoyar la toma de decisiones del negocio.

## 2. Problema de negocio

Una empresa comercial necesita conocer mejor el comportamiento de sus clientes y el desempeño de sus ventas para optimizar sus estrategias comerciales y de marketing.

Actualmente, disponer de información sobre clientes, productos, categorías y transacciones no es suficiente: es necesario relacionar estos datos y analizarlos para identificar patrones de consumo, oportunidades de captación y segmentos de clientes de mayor valor.

A partir de esta necesidad, el proyecto busca responder las siguientes preguntas:

- ¿Quiénes son los clientes que generan mayores ingresos para la empresa?
- ¿Qué clientes todavía no han realizado compras y podrían representar oportunidades de captación?
- ¿Cuáles son las categorías de productos que generan mayores ingresos en cada período?
- ¿Cómo evoluciona el rendimiento comercial de cada categoría a lo largo del tiempo?
- ¿Qué clientes presentan un mayor nivel de gasto y podrían recibir beneficios comerciales diferenciados?

La información obtenida permitirá diseñar estrategias de marketing segmentadas, mejorar la retención de clientes, identificar oportunidades de venta y optimizar la planificación comercial.

## 3. Modelo de datos

La base de datos `capstone_project` contempla cuatro entidades principales:

| Tabla | Descripción |
|---|---|
| `clientes` | Almacena información personal y datos de contacto de los clientes. |
| `productos` | Contiene el catálogo de productos, sus precios y su relación con las categorías. |
| `categorias` | Clasifica los productos según su categoría comercial. |
| `ventas` | Registra las transacciones realizadas por los clientes y los productos adquiridos. |

Las relaciones entre las tablas permiten vincular cada venta con el cliente que la realizó y el producto adquirido. A su vez, cada producto se relaciona con una categoría.

La integridad referencial se establece mediante claves primarias y foráneas.

## 4. Análisis de negocio y principales hallazgos

Se desarrollaron consultas SQL para responder diferentes necesidades comerciales.

### 4.1. Identificación de clientes sin compras

**Objetivo:** identificar los clientes registrados que todavía no realizaron transacciones.

**Aplicación al negocio:**

- Identificar oportunidades de captación de nuevos compradores.
- Planificar campañas de marketing para clientes que todavía no concretaron una compra.
- Detectar información de contacto faltante, como números telefónicos o correos electrónicos.
- Analizar características de los clientes sin compras para mejorar las estrategias de captación.

### 4.2. Ranking de categorías por ingresos mensuales

**Objetivo:** identificar las categorías que generan mayores ingresos en cada período y analizar su evolución a lo largo del tiempo.

Se utilizan expresiones de tabla comunes (CTE) y funciones de ventana para calcular:

- Ranking de categorías según los ingresos generados en cada mes.
- Ingresos acumulados de cada categoría a lo largo del tiempo.
- Promedio de ingresos por categoría.
- Clasificación del rendimiento mensual respecto de su promedio.

**Aplicación al negocio:**

- Identificar las categorías con mejor desempeño comercial.
- Detectar tendencias de crecimiento o disminución de ingresos.
- Reconocer períodos de rendimiento superior o inferior al promedio.
- Orientar las campañas promocionales y la planificación de inventario.

### 4.3. Identificación de los cinco clientes con mayor gasto

**Objetivo:** identificar a los cinco clientes que generan mayores ingresos para la empresa a partir del importe acumulado de sus compras.

Se utiliza `GROUP BY` junto con las funciones de agregación `COUNT()` y `SUM()` para calcular la cantidad de compras y el gasto total de cada cliente.

Posteriormente, se aplica `ROW_NUMBER()` para establecer un ranking y seleccionar exactamente los cinco primeros clientes.

**Aplicación al negocio:**

- Identificar clientes de mayor valor comercial según su gasto acumulado.
- Diseñar programas de fidelización y beneficios exclusivos.
- Desarrollar promociones y ofertas personalizadas.
- Mejorar las estrategias de retención y aumentar la frecuencia de compra.
- Orientar los esfuerzos comerciales hacia los clientes que generan mayores ingresos.

### 4.4. Principales resultados esperados

El análisis permite obtener una visión integrada del comportamiento comercial desde dos perspectivas:

**Perspectiva de clientes:**
- Detección de clientes sin compras.
- Identificación de oportunidades de captación.
- Clasificación de clientes según su gasto total.
- Identificación de clientes potencialmente premium.

**Perspectiva de ventas:**
- Ranking mensual de categorías según ingresos.
- Evolución acumulada de ingresos por categoría.
- Comparación del rendimiento mensual con el promedio de cada categoría.
- Identificación de oportunidades para optimizar las acciones comerciales.

Los resultados concretos de cada análisis se obtienen al ejecutar los scripts SQL sobre los datos cargados en la base de datos.

## 5. Tecnologías utilizadas

- **PostgreSQL:** motor de base de datos relacional.
- **SQL:** creación de estructuras, carga, consulta y análisis de datos.
- **DBeaver:** cliente gráfico para administrar y ejecutar consultas SQL.
- **Git y GitHub:** control de versiones y publicación del proyecto.

## 6. Cómo ejecutar el proyecto

### Requisitos previos

Para ejecutar el proyecto se necesita:

- Tener PostgreSQL instalado y funcionando.
- Contar con un usuario que tenga permisos para crear bases de datos y tablas.
- Disponer de DBeaver o del cliente de línea de comandos `psql`.
- Descargar o clonar este repositorio.

### Paso 1. Clonar el repositorio

Desde una terminal, ejecutar:

```bash
git clone https://github.com/motatan79/Coder-House-SQL.git
```

Ingresar al directorio del proyecto:

```bash
cd Coder-House-SQL
```

Cambiar a la rama correspondiente:

```bash
git switch proyecto_capstone
```

### Paso 2. Crear la base de datos

Conectarse a PostgreSQL utilizando un usuario con permisos suficientes y ejecutar:

```sql
CREATE DATABASE capstone_project;
```

### Paso 3. Crear las tablas y cargar los datos

Conectarse a la base de datos `capstone_project` y ejecutar el script SQL correspondiente a la creación de tablas y carga inicial de datos.

Este proceso debe establecer las relaciones y restricciones definidas en el modelo de datos.

### Paso 4. Ejecutar las consultas de análisis

Una vez creada la estructura y cargados los datos, ejecutar los scripts de análisis de negocio.

Se recomienda respetar el orden de ejecución definido en los archivos SQL del repositorio.

### Ejecución mediante DBeaver

1. Crear la base de datos `capstone_project` desde una conexión existente.
2. Abrir una nueva conexión o seleccionar la base de datos `capstone_project`.
3. Abrir el archivo SQL del proyecto.
4. Ejecutar el script de creación de tablas y carga de datos.
5. Ejecutar las consultas de análisis.
6. Revisar los resultados en la grilla de resultados de DBeaver.

**Importante:** si los scripts contienen el comando `\c`, este debe ejecutarse desde `psql`, ya que es un metacomando propio de ese cliente y no una sentencia SQL reconocida por DBeaver.

## 7. Consideraciones y limitaciones

- El análisis de ingresos se basa en los precios registrados en la tabla de productos.
- Cada registro de la tabla `ventas` representa una venta de un producto. Al no existir un campo de cantidad, se asume una unidad por registro.
- Los ingresos calculados representan importes brutos y no contemplan costos, descuentos, devoluciones ni otros componentes necesarios para calcular rentabilidad.
- La clasificación de clientes premium se establece mediante el gasto total acumulado y no representa una medición integral del valor de vida del cliente (Customer Lifetime Value).

## 8. Autor

Proyecto desarrollado por **Moisés Pirela** como trabajo final del curso SQL de Coderhouse.
