# Dashboard comercial en Power BI

Proyecto final del curso de Power BI. Analiza 10,000 pedidos de una empresa ficticia de suministros de oficina en EE. UU. (2023 y 2024) para responder tres preguntas:

1. ¿Cómo evolucionan los pedidos, las ventas y los costos?
2. ¿Qué tan rápido se entregan los pedidos?
3. ¿Dónde se gana y dónde se pierde dinero?

## Hallazgo principal: los descuentos desde 30% destruyen la ganancia

| Descuento | Pedidos | Ventas (USD) | Ganancia (USD) | Margen |
|---|---:|---:|---:|---:|
| 0% | 5,207 | 5,851,611 | 1,809,953 | 30.9% |
| 10% | 1,172 | 1,265,457 | 291,192 | 23.0% |
| 15% | 643 | 574,807 | 114,734 | 20.0% |
| 20% | 1,626 | 1,465,537 | 192,941 | 13.2% |
| 30% | 559 | 438,748 | 3,021 | 0.7% |
| 40% | 463 | 235,586 | -31,310 | -13.3% |
| 50% | 330 | 166,663 | -59,672 | -35.8% |

Los 853 pedidos con pérdida tienen un descuento de 30% o más. **Recomendación:** fijar 20% como tope y pedir aprobación para superarlo.

## Cifras generales

| Ventas | Costo | Ganancia | Margen | Pedidos rentables | Entregas rápidas |
|---:|---:|---:|---:|---:|---:|
| USD 9,998,410 | USD 7,677,551 | USD 2,320,859 | 23.2% | 91.5% | 20.4% |

"Entregas rápidas" son los pedidos enviados por Same Day o First Class. Las cifras cubren todos los datos, sin filtros.

## Páginas del reporte

### General
Pedidos, costo, evolución mensual y los principales productos, clientes y ciudades por ventas.

![Página General](img/general.jpg)

### Desempeño
Entregas rápidas, días de envío por región, modalidades y pedidos por nivel de descuento.

![Página Desempeño](img/desempeno.jpg)

### Rentabilidad
Ventas, ganancia y margen por segmento, categoría, subcategoría y nivel de descuento.

![Página Rentabilidad](img/rentabilidad.jpg)

Las tres páginas comparten los filtros de segmento, año y mes, y tienen botones de navegación.

## Modelo de datos

```mermaid
erDiagram
    DIM_CLIENTE ||--o{ FACT_HECHOS : ID_CLIENTE
    DIM_PRODUCTO ||--o{ FACT_HECHOS : ID_PRODUCTO
    DIM_GEO ||--o{ FACT_HECHOS : ID_GEO
    DIM_ENVIO ||--o{ FACT_HECHOS : ID_ENVIO
    DIM_TIEMPO ||--o{ FACT_HECHOS : ID_TIEMPO
    DIM_CALENDARIO ||--o{ DIM_TIEMPO : order_date
```

## Tecnologías usadas

| Tecnología | Para qué se usó |
|---|---|
| **Power BI Desktop** | Reporte de tres páginas con filtros sincronizados y botones de navegación |
| **DAX** | 14 medidas y una columna calculada para los indicadores del negocio |
| **Power Query (lenguaje M)** | Limpieza de textos, tipos de datos, duplicados y tabla calendario |
| **Modelado dimensional** | Una tabla de hechos, cinco dimensiones y un calendario |
| **Git y GitHub** | Publicación y documentación del proyecto |

### DAX en este proyecto

- **Indicadores:** ventas, costo, ganancia, margen, pedidos rentables y entregas rápidas, con `SUM`, `AVERAGE`, `DISTINCTCOUNT` y `DIVIDE`.
- **Cambio de contexto de filtro:** `CALCULATE` y `KEEPFILTERS`.
- **Inteligencia de tiempo:** variación mensual de pedidos con `DATEADD` y variables (`VAR`).
- **Clasificación y ranking:** `SWITCH` para los tramos de descuento y `TOPN` para el segmento líder.

Ejemplo, el porcentaje de pedidos que dejan ganancia:

```dax
% Pedidos Rentables =
DIVIDE (
    CALCULATE ( [Total Pedidos], FACT_HECHOS[profit] > 0 ),
    [Total Pedidos],
    0
)
```

Código completo: [medidas DAX](modelo/medidas.dax) y [consultas de Power Query](modelo/power_query.pq).

## Cómo abrirlo

1. Descarga `proyecto_final.pbix` y ábrelo con Power BI Desktop. Los datos ya vienen incluidos.
2. Para actualizarlos, baja el CSV de 10,000 filas desde la fuente y cambia su ruta en Power Query.

## Datos

[Sales Orders, de Databrighten](https://databrighten.com/datasets/sales-orders/). Son datos sintéticos con licencia CC0: los clientes y las empresas no son reales.

## Autor

Christian Loyaga · [LinkedIn](https://www.linkedin.com/in/christian-loyaga)
