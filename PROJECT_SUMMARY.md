# Resumen del Proyecto: Stealth Triple RSI (Refactorización Avanzada MQL5)

## Objetivo Principal
Transformar un indicador base (`Stealth_Triple_RSI_V6`) propenso a congelamientos y con problemas de superposición visual (líneas de nivel cortando el RSI) en una herramienta de nivel institucional: rápida, eficiente, matemáticamente pura y con un orden de capas (Z-Order) visualmente perfecto en MetaTrader 5.

## Problemas Resueltos y Arquitectura Final (Versión 9.0)

### 1. Eliminación de Congelamientos (Saturación por Objetos)
- **Problema:** El código original borraba y recreaba objetos de tipo rectángulo (`OBJ_RECTANGLE`) en cada tick de precio usando `ObjectsDeleteAll`, saturando el hilo de renderizado y congelando terminales en hardware antiguo.
- **Solución:** Migración completa a Arquitectura de Buffers Nativos de MQL5. Se usan 8 Plots tipo `DRAW_FILLING` (que consumen 16 buffers de datos en pares) para pintar las zonas de fondo de manera nativa sin consumir recursos de la CPU.

### 2. Estabilidad de la Memoria (El Bug de los RSIs invisibles)
- **Problema:** Al apagar zonas gráficas dinámicamente usando la propiedad `DRAW_NONE` en la función `OnInit`, MetaTrader rompía el encadenamiento de la memoria gráfica, desplazando los índices de las memorias posteriores. Esto provocaba que los RSIs leyeran los arrays equivocados y desaparecieran del gráfico.
- **Solución:** Implementación de "Limpieza Segura" (Safe Nulling). Los gráficos que no se usan mantienen su tipo estructural en memoria, pero se ocultan aplicando el color transparente `clrNONE`, apagando los tickers con `PLOT_SHOW_DATA = false`, e inyectando vacíos con `EMPTY_VALUE`. La estructura de memoria se blinda contra desplazamientos.

### 3. Control Absoluto del Z-Order (Dominio sobre los Niveles Nativos)
- **Problema:** La línea del nivel 50% cortaba y se dibujaba sobre el RSI. MT5 fuerza a que sus niveles nativos (`INDICATOR_LEVELS`) se dibujen en primer plano, siendo imposible mandarlos al fondo mediante propiedades convencionales.
- **Solución (Arquitectura Híbrida: Vectores + Anclas Fantasmas):**
  - **Borrado Nativo:** Se eliminaron de raíz los niveles nativos de MT5 (`IndicatorSetInteger(INDICATOR_LEVELS, 0)`).
  - **Anclas Fantasmas para la Escala:** Se agregaron 9 Buffers invisibles (`DRAW_LINE`, `clrNONE`) que simplemente se alimentan con los valores fijos de los niveles. Esto engaña al algoritmo de Auto-escala de MT5 (Eje Y) para que el gráfico no colapse y respete las medidas.
  - **Vectores Visuales al Fondo:** Las líneas punteadas/sólidas visibles ahora son Objetos Gráficos Vectoriales (`OBJ_HLINE`) construidos en `OnInit`. Gracias a la propiedad `OBJPROP_BACK = true`, la tarjeta gráfica renderiza estas líneas en la capa de "Fondo Absoluto" detrás de las Zonas y detrás del RSI. Se programó su recolección de basura automática en `OnDeinit`.

## Mapa Actual de Memoria (28 Buffers, 20 Plots)
1. **Fondo Absoluto (Plots 0-7, Buffers 0-15):** 8 Zonas de color (`DRAW_FILLING`).
2. **Capa Invisible (Plots 8-16, Buffers 16-24):** 9 Anclas de escala para dimensionamiento vertical (`DRAW_LINE` transparentes).
3. **Capa Frontal (Plots 17-19, Buffers 25-27):** 3 Líneas de RSI rápidas, medias y lentas (`DRAW_LINE`).

## Archivo Base
El archivo en el directorio local de trabajo es `Stealth_Triple_RSI_V6.mq5` el cual contiene todo este código (marcado internamente como Versión 9.0) y ha sido commiteado de forma segura en la rama de control de versiones.
