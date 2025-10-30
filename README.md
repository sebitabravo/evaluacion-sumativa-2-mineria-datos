# Guía de Funcionalidades en R - Explicación del Código

Este documento explica las funcionalidades y operadores más comunes que se repiten en tu código de R.

---

## 📦 Operadores y Conceptos Básicos

### `%>%` (Pipe / Tubería)
**Qué hace:** Encadena operaciones. Toma el resultado de la izquierda y lo pasa como primer argumento a la función de la derecha.

**Ejemplo:**
```r
datos %>% filter(ANNIO > 2010) %>% select(NOMBRE_CARRERA)
# Es equivalente a:
select(filter(datos, ANNIO > 2010), NOMBRE_CARRERA)
```

---

## 🔧 Funciones de Manipulación de Datos (dplyr)

### `rename()`
**Qué hace:** Renombra columnas del DataFrame.

**Ejemplo del código:**
```r
datos %>% rename(ANNIO = ANNIO, TOTAL_TITULADOS = TOTAL.TITULADOS)
```
Cambia `TOTAL.TITULADOS` a `TOTAL_TITULADOS` (reemplaza puntos por guiones bajos).

---

### `mutate()`
**Qué hace:** Crea nuevas columnas o modifica columnas existentes.

**Ejemplos del código:**
```r
# Limpiar texto
mutate(PROMEDIO_EDAD_HOMBRE = gsub(",+$", "", PROMEDIO_EDAD_HOMBRE))

# Convertir tipos de datos
mutate(ANNIO = as.numeric(ANNIO))
```

---

### `select()`
**Qué hace:** Selecciona o elimina columnas específicas.

**Ejemplo del código:**
```r
select(-CODIGO_INSTITUCION, -CODIGO_CARRERA)  # Elimina estas columnas (el - significa "sacar")
```

---

### `filter()`
**Qué hace:** Filtra filas que cumplen una condición.

**Ejemplos del código:**
```r
filter(ANNIO > 0)  # Solo filas donde ANNIO es mayor a 0
filter(REGION %in% top_5_regiones)  # Solo filas donde REGION está en la lista top_5
filter(!is.na(AREA_CONOCIMIENTO) & AREA_CONOCIMIENTO != "")  # Sin valores vacíos o NA
```

---

### `group_by()`
**Qué hace:** Agrupa datos por una o más columnas para hacer operaciones por grupo.

**Ejemplo del código:**
```r
group_by(ANNIO)  # Agrupa todos los datos por año
group_by(ANNIO, REGION)  # Agrupa por año Y región
```

---

### `summarise()` / `summarize()`
**Qué hace:** Resume datos (generalmente después de `group_by()`). Calcula estadísticas como suma, promedio, etc.

**Ejemplos del código:**
```r
summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE))
# Suma todos los titulados y crea una columna llamada "Total_Titulados"

summarise(Mujeres = sum(TITULADOS_MUJERES_POR_PROGRAMA, na.rm = TRUE),
          Hombres = sum(TITULADOS_HOMBRES_POR_PROGRAMA, na.rm = TRUE))
# Suma por separado mujeres y hombres
```

**Nota:** `.groups = 'drop'` al final elimina el agrupamiento después del resumen.

---

### `arrange()`
**Qué hace:** Ordena las filas por una o más columnas.

**Ejemplos del código:**
```r
arrange(ANNIO)  # Ordena de menor a mayor (ascendente)
arrange(desc(Total_Titulados))  # Ordena de mayor a menor (descendente)
```

---

### `head()`
**Qué hace:** Toma las primeras N filas.

**Ejemplo del código:**
```r
head(10)  # Toma las primeras 10 filas
head(5)   # Toma las primeras 5 filas
```

---

### `pull()`
**Qué hace:** Extrae una columna como un vector (lista de valores).

**Ejemplo del código:**
```r
pull(REGION)  # Obtiene solo los valores de la columna REGION como vector
```

---

### `pivot_longer()`
**Qué hace:** Transforma datos de formato "ancho" a formato "largo". Convierte varias columnas en dos: una de nombres y otra de valores.

**Ejemplo del código:**
```r
pivot_longer(cols = c(Mujeres, Hombres), names_to = "Genero", values_to = "Total_Titulados")

# Antes:  Mujeres | Hombres
#         1000    | 800
# Después: Genero  | Total_Titulados
#          Mujeres | 1000
#          Hombres | 800
```

---

### `bind_rows()`
**Qué hace:** Une DataFrames verticalmente (pone uno debajo del otro).

**Ejemplo del código:**
```r
bind_rows(nivel_1, nivel_2, nivel_3)  # Combina las tres tablas en una
```

---

## 🧹 Funciones de Limpieza de Datos

### `gsub()`
**Qué hace:** Busca y reemplaza texto o patrones.

**Ejemplos del código:**
```r
gsub(",+$", "", texto)     # Quita comas al final
gsub(",", ".", texto)      # Reemplaza comas por puntos
gsub("TIT_", "", ANNIO)    # Quita el prefijo "TIT_"
```

---

### `as.numeric()`
**Qué hace:** Convierte texto a número.

**Ejemplo del código:**
```r
mutate(ANNIO = as.numeric(ANNIO))  # Convierte la columna a números
```

---

### `across(everything(), ...)`
**Qué hace:** Aplica una función a todas las columnas.

**Ejemplo del código:**
```r
mutate(across(everything(), ~replace(., is.na(.) | . == "", "0")))
# Reemplaza valores vacíos ("") y NA por "0" en TODAS las columnas
```

---

### `na.rm = TRUE`
**Qué hace:** Ignora valores NA (valores faltantes) al calcular.

**Ejemplo:**
```r
sum(TOTAL_TITULADOS, na.rm = TRUE)  # Suma ignorando NAs
```

---

## 📊 Funciones de Visualización (ggplot2)

### `ggplot()`
**Qué hace:** Crea un gráfico. Define los datos y la estética (qué va en x, y, colores, etc.).

**Estructura básica:**
```r
ggplot(datos, aes(x = columna_x, y = columna_y))
```

---

### `aes()`
**Qué hace:** Define la "estética" del gráfico (qué columnas van en cada eje, colores, tamaños, etc.).

**Ejemplos del código:**
```r
aes(x = ANNIO, y = Total_Titulados)  # X e Y del gráfico
aes(x = ANNIO, y = Total_Titulados, color = REGION)  # Con color por región
aes(fill = Genero)  # Color de relleno según género
```

---

### Geometrías `geom_*()`
**Qué hace:** Define el tipo de gráfico (línea, barra, puntos, etc.).

| Función | Qué hace |
|---------|----------|
| `geom_line()` | Gráfico de líneas |
| `geom_point()` | Gráfico de puntos (dispersión) |
| `geom_area()` | Área bajo una línea |
| `geom_col()` | Gráfico de barras/columnas |
| `geom_text()` | Agregar texto al gráfico |

**Ejemplos del código:**
```r
geom_line(color = "#2C5E8B", linewidth = 1.2)  # Línea azul, grosor 1.2
geom_point(size = 3)  # Puntos de tamaño 3
geom_col(fill = "#E63946")  # Barras rojas
```

---

### `coord_flip()`
**Qué hace:** Voltea el gráfico (intercambia eje X con Y). Útil para barras horizontales.

**Ejemplo del código:**
```r
coord_flip()  # Convierte barras verticales en horizontales
```

---

### `coord_polar()`
**Qué hace:** Convierte el gráfico a coordenadas polares (para gráficos circulares/pie).

**Ejemplo del código:**
```r
coord_polar("y", start = 0)  # Para gráfico de torta
```

---

### `scale_y_continuous()`
**Qué hace:** Personaliza el eje Y (formato de números, límites, etc.).

**Ejemplo del código:**
```r
scale_y_continuous(labels = label_comma())  # Formatea números con comas (1,000 en vez de 1000)
```

---

### `scale_fill_manual()` / `scale_color_manual()`
**Qué hace:** Define colores personalizados para categorías.

**Ejemplo del código:**
```r
scale_fill_manual(values = c("Mujeres" = "#FF6B9D", "Hombres" = "#4A90E2"))
# Mujeres en rosado, Hombres en azul
```

---

### `labs()`
**Qué hace:** Define etiquetas del gráfico (título, ejes, leyenda, pie de página).

**Ejemplo del código:**
```r
labs(title = "Evolución de Titulados",
     x = "Año",
     y = "Número de Titulados",
     caption = "Fuente: Datos 2007-2020")
```

---

### `theme_minimal()` / `theme()`
**Qué hace:** Personaliza la apariencia del gráfico.

- `theme_minimal()`: Aplica un tema limpio y minimalista
- `theme()`: Personaliza elementos específicos

**Ejemplos del código:**
```r
theme_minimal()  # Tema base limpio

theme(
  plot.title = element_text(face = "bold", size = 14, hjust = 0.5),  # Título en negrita, centrado
  legend.position = "bottom",  # Leyenda abajo
  axis.text.x = element_text(angle = 45, hjust = 1)  # Texto del eje X rotado 45°
)
```

---

### `facet_wrap()`
**Qué hace:** Crea múltiples mini-gráficos divididos por una variable.

**Ejemplo del código:**
```r
facet_wrap(~ Nivel, scales = "free_x", ncol = 3)
# Crea 3 gráficos (uno por cada Nivel), en 3 columnas
```

---

### `reorder()`
**Qué hace:** Reordena una variable categórica según otra variable numérica.

**Ejemplo del código:**
```r
aes(x = reorder(REGION, Total_Titulados), y = Total_Titulados)
# Ordena las regiones de menor a mayor según Total_Titulados
```

---

### `ggsave()`
**Qué hace:** Guarda el gráfico en un archivo (PNG, PDF, etc.).

**Ejemplo del código:**
```r
ggsave("ruta/archivo.png", grafico_1, width = 10, height = 6, dpi = 300)
# Guarda el gráfico en PNG, 10x6 pulgadas, 300 DPI (alta calidad)
```

---

## 📂 Funciones de Archivos

### `read.csv()`
**Qué hace:** Lee un archivo CSV y lo carga como DataFrame.

**Ejemplo del código:**
```r
read.csv(ruta, sep=";", stringsAsFactors = FALSE)
# Lee CSV con separador ";" y sin convertir texto a factores
```

---

### `write.csv()`
**Qué hace:** Guarda un DataFrame en un archivo CSV.

**Ejemplo del código:**
```r
write.csv(datos, "archivo_limpio.csv", row.names = FALSE)
# Guarda sin incluir números de fila
```

---

### `dir.create()`
**Qué hace:** Crea una carpeta/directorio.

**Ejemplo del código:**
```r
dir.create("graficos", showWarnings = FALSE)
# Crea carpeta "graficos", sin mostrar advertencias si ya existe
```

---

## 🎨 Otros Conceptos

### `label_comma()`
**Qué hace:** Formatea números con separadores de miles (comas).

**Ejemplo:** `1000` → `1,000` | `1000000` → `1,000,000`

---

### Parámetros comunes en `geom_*`
- `color`: Color de líneas o bordes
- `fill`: Color de relleno
- `size`: Tamaño de puntos o líneas
- `linewidth`: Grosor de líneas
- `alpha`: Transparencia (0 = transparente, 1 = opaco)
- `show.legend`: Mostrar u ocultar leyenda

---

### Símbolos especiales
- `~`: Fórmula (usado en `across()`, `facet_wrap()`, etc.)
- `%in%`: Verifica si un valor está en una lista
- `!`: Negación (NOT)
- `&`: Y lógico (AND)
- `|`: O lógico (OR)
- `-` en `select()`: Elimina columnas

---

## 📝 Resumen del Flujo General

Tu código sigue este patrón:

1. **Cargar datos:** `read.csv()`
2. **Limpiar datos:** `rename()`, `mutate()`, `filter()`, `select()`
3. **Agrupar y resumir:** `group_by()` + `summarise()`
4. **Ordenar y filtrar top N:** `arrange()` + `head()`
5. **Crear gráfico:** `ggplot()` + `geom_*()` + `theme()` + `labs()`
6. **Guardar gráfico:** `ggsave()`

---

## 🚀 Ejemplo Completo Explicado

```r
# PASO 1: Filtrar solo años válidos
datos %>%
  filter(ANNIO > 0) %>%

# PASO 2: Agrupar por año
  group_by(ANNIO) %>%

# PASO 3: Sumar titulados por año
  summarise(Total = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%

# PASO 4: Ordenar de menor a mayor año
  arrange(ANNIO) %>%

# PASO 5: Crear gráfico de línea
  ggplot(aes(x = ANNIO, y = Total)) +
  geom_line() +
  labs(title = "Evolución de Titulados")
```

---

**Fin del documento** 📖
