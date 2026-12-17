/* =====================================================================
   PASO 0 - AUDITORÍA DE CALIDAD (antes de analizar, mirar los datos)
   ===================================================================== */

-- 0.1 Tipos de datos: confirmamos que las fechas sean timestamp y los montos NUMERIC.
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
AND table_name IN ('clientes', 'productos', 'ventas', 'categorias');

-- 0.2 Nulos en columnas críticas. 
-- Tabla ventas
SELECT
	 COUNT(*) AS filas_totales
	,count(*) - count(v.fecha) AS fecha_nula
	,count(*) - count(v.id_producto) AS preco_nulo
	,count(*) - count(v.id_venta) AS descuento_nulo
FROM ventas v;

-- Tabla clientes
-- Para conocer los clientes sin datos importantes para contactarlos, por ejemplo, teléfono o email
SELECT 
	 count(*) - count(c.telefono) AS clientes_sin_telefono
	,count(*) - count(c.email) AS clientes_sin_telefono
FROM clientes c;

-- Tabla productos
-- Productos cargados incorrectamente (sin precio, stock o categoría)
SELECT 
	 count(*) - count(p.nombre) AS productos_sin_precio
	,count(*) - count(p.stock) AS productos_sin_stock
	,count(*) - count(p.id_categoria) AS productos_sin_categoria
FROM productos p  

/*
PROBLEMA DE NEGOCIO RESUELTO: 
	POSIBLES NUEVOS CLIENTES
	El conocimiento de la cartera de clientes (activos e inactivos) ayuda a mejorar la planificación de futuras promociones.
	A partir del estudio de estrategias de marketing telefónico se determinó que el grupo de clientes en nuestras tiendas
	entre 25 y 40 años son aquellos que contestan a llamadas telefónicas para ofrecer promociones y captarlos significaría un aumento
	sustanciales en nuestras ventas. 
	
	Para aquellos clientes Sin Teléfono se realizará el contacto vía email esperando recopilar la información faltante y ofrecerles 
	las promociones. 
	Además, con esta información podría hacerse un estudio de los integrantes del grupo sin compra para establecer la relación, 
	por ejemplo, de edad, estado civil, sexo, y así mejorar la oferta e interés en el producto de la empresa.
*/
SELECT 
		 c.id_cliente
		,c.nombre
		,c.edad
		,CASE 
			WHEN c.edad BETWEEN 25 AND 45 THEN 'Potencial cliente'
			ELSE 'Ignorar'
		END AS estado_cliente
		,COALESCE(c.telefono, 'Sin Teléfono') AS estado_contacto
		,COALESCE(c.email, 'Sin email') AS estado_email
		,COALESCE(v.id_cliente::text, 'Sin Compras') AS estado_compra
FROM clientes c  
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_cliente IS NULL
ORDER BY c.id_cliente
;

/*
PROBLEMA DE NEGOCIO RESUELTO: 
	RANKING DE CATEGORÍAS MAS VENDIDAS (ingreso total) SEGÚN AÑO y MES 
	El análisis mensual de los ingresos generados por cada categoría permite identificar cuáles son las categorías 
    que tienen un mejor desempeño comercial y cómo evoluciona su participación en las ventas a lo largo del tiempo.
    A partir de esta información, la empresa puede establecer un ranking de categorías según los ingresos obtenidos
    en cada período, identificando aquellas que generan mayores resultados y aquellas cuyo rendimiento se encuentra 
    por debajo del promedio histórico de su categoría.
    El cálculo del ingreso acumulado mes a mes permite evaluar la evolución de cada categoría, detectar tendencias 
    de crecimiento o disminución y analizar su comportamiento comercial a lo largo del tiempo.
    Además, la comparación de los ingresos mensuales con el promedio de ventas de cada categoría permite identificar 
    períodos exitosos y períodos de bajo rendimiento, facilitando la planificación de futuras estrategias comerciales 
    y promociones.
    Con estos resultados, la empresa puede orientar sus inversiones en marketing, priorizar las categorías con mejor 
    desempeño, diseñar acciones para impulsar aquellas con menor rendimiento y optimizar la planificación de su inventario 
    de acuerdo con la demanda observada.
*/
	
-- CTE para calcular ventas mensuales 
WITH ventas_mensuales AS 
(	SELECT 
		 -- Extracción de año y mes para día de venta
		 TO_CHAR(v.fecha, 'YYYY-MM') AS año_mes_venta
		,UPPER(c.nombre) AS categoria
		,SUM(p.precio) AS ingreso_total
	FROM
		ventas v
	JOIN productos p ON v.id_producto = p.id_producto
	JOIN categorias c ON p.id_categoria = c.id_categoria
	GROUP BY 1,2
),

-- CTE para calcular métricas considerando categorías particulares 
metricas_ventana AS (
	SELECT
	 	vm.categoria
	 	,vm.año_mes_venta
	 	,vm.ingreso_total
	 	-- Uso de función RANK() para calcular el orden de las ventas según el ingreso generado dentro del mismo mes-año
		,RANK() OVER (PARTITION BY vm.año_mes_venta ORDER BY vm.ingreso_total DESC) AS ranking_categorias
		-- Cálculo acumulado de ingresos por categoría mes a mes
		,SUM(vm.ingreso_total) OVER (PARTITION BY vm.categoria ORDER BY vm.año_mes_venta ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado_mes_a_mes
		-- Promedio general de ventas por categoría
		,AVG(vm.ingreso_total) OVER (PARTITION BY vm.categoria) AS avg_venta_categoria
	FROM 
		ventas_mensuales vm 
		
)

SELECT
	 mv.categoria
	,mv.año_mes_venta
	,mv.ingreso_total
	,mv.ranking_categorias
	,mv.acumulado_mes_a_mes
	,mv.avg_venta_categoria
	-- CONDICIONAL para generar la situación de las ventas en el mes
	,CASE 
		WHEN mv.ingreso_total >= mv.avg_venta_categoria THEN 'Exitoso'
		ELSE 'Bajo el promedio'
	END AS situacion_venta_mes
FROM 
	metricas_ventana mv
ORDER BY mv.año_mes_venta
;

/*
PROBLEMA DE NEGOCIO RESUELTO: 
    IDENTIFICACIÓN DE LOS 5 CLIENTES CON MAYOR GASTO TOTAL
    El conocimiento del comportamiento de compra de los clientes permite identificar aquellos 
    que generan mayores ingresos para la empresa y reconocer a los consumidores con mayor valor comercial.
    A partir del análisis del historial de ventas, se calcula el número de compras realizadas y el importe
    total acumulado por cada cliente, permitiendo establecer un ranking de acuerdo con el gasto generado.
    Mediante esta clasificación se identifican los cinco clientes con mayor volumen de gasto, quienes serán 
    considerados clientes premium y podrán recibir un tratamiento comercial diferenciado, como promociones 
    exclusivas, beneficios especiales, programas de fidelización y ofertas personalizadas.
    Para el resto de los clientes se mantiene la clasificación de clientes regulares, sobre los cuales podrán
    diseñarse estrategias comerciales orientadas a incrementar su frecuencia de compra y el importe promedio 
    de sus transacciones.
    Adicionalmente, la información de contacto, edad y comportamiento de compra permite desarrollar campañas 
    de marketing segmentadas, seleccionar los canales de comunicación más adecuados y fortalecer la relación
    comercial con los clientes de mayor valor.
    Con esta información, la empresa puede optimizar sus estrategias de fidelización, mejorar la retención de 
    clientes y orientar sus esfuerzos comerciales hacia aquellos consumidores que representan una mayor 
    contribución a los ingresos del negocio.
    
    Los clientes PREMIUM se ubican en un rango de edad entre 25 y 45 años, que según los estudios de marketing
    de nuestra compañía identificaron como el mejor grupo para ofrecer los mejores beneficios y promociones.
*/


WITH resumen_ventas_cliente
AS 
(
	SELECT 
	     c.id_cliente
	    ,c.nombre
	    ,c.edad
	    ,c.email 
	    ,c.telefono 
		,COUNT(v.id_venta) AS numero_ventas
		,SUM(p.precio) AS total_ventas
	FROM clientes c
	JOIN ventas v ON c.id_cliente = v.id_cliente 
	JOIN productos p ON v.id_producto = p.id_producto
	GROUP BY 1, 2, 3,4,5
),
rank_clientes AS 
(
	SELECT 
		 rvc.*
		,ROW_NUMBER() OVER (ORDER BY rvc.total_ventas DESC, rvc.id_cliente) AS ranking_clientes 
		-- Generación de ranking de clientes basado en las compras totales realizadas, en este
		-- caso no existirán empates
	FROM resumen_ventas_cliente rvc
)

SELECT
	 rc.nombre
	,rc.edad
	,rc.email
	,COALESCE(rc.telefono, 'SIN TELEFONO') AS telefono
	,CASE 
		WHEN ranking_clientes BETWEEN 1 AND 5 THEN 'CLIENTE PREMIUM' 
		ELSE 'cliente regular'
		-- Clientes TOP 5 serán tratados como PREMIUM
	 END AS condición_cliente
FROM rank_clientes rc
;


