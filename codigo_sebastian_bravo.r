# Inslacion de librerías
install.packages(c("dplyr", "tidyr", "ggplot2", "scales"))

# Librerías
library(dplyr)
library(ggplot2)
library(scales)
library(tidyr)

# PARTE I - LIMPIEZA DE DATOS

ruta = "/Users/sebita/Developer/Mineria-Datos/evalacion/titulados_historico 2007_2020.csv"
datos_raw = read.csv(ruta, sep=";", stringsAsFactors = FALSE)

# Renombrar columnas
datos = datos_raw %>%
  rename(
    ANNIO = ANNIO,
    TOTAL_TITULADOS = TOTAL.TITULADOS,
    TITULADOS_MUJERES_POR_PROGRAMA = TITULADOS.MUJERES.POR.PROGRAMA,
    TITULADOS_HOMBRES_POR_PROGRAMA = TITULADOS.HOMBRES.POR.PROGRAMA,
    CLASIFICACION_NIVEL_1 = CLASIFICACION.INSTITUCION.NIVEL.1,
    CLASIFICACION_NIVEL_2 = CLASIFICACION.INSTITUCION.NIVEL.2,
    CLASIFICACION_NIVEL_3 = CLASIFICACION.INSTITUCION.NIVEL.3,
    CODIGO_INSTITUCION = CODIGO.INSTITUCION,
    NOMBRE_INSTITUCION = NOMBRE.INSTITUCION,
    COMUNA = COMUNA,
    PROVINCIA = PROVINCIA,
    REGION = REGION,
    NOMBRE_SEDE = NOMBRE.SEDE,
    NOMBRE_CARRERA = NOMBRE.CARRERA,
    AREA_CONOCIMIENTO = AREA.DEL.CONOCIMIENTO,
    AREA = CINE.F_97.AREA,
    SUBAREA = CINE.F_97.SUBAREA,
    AREA_CARRERA_GENERICA = AREA.CARRERA.GENERICA,
    NIVEL_GLOBAL = NIVEL.GLOBAL,
    CARRERA_CLASIFICACION_NIVEL_1 = CARRERA.CLASIFICACION.NIVEL.1,
    CARRERA_CLASIFICACION_NIVEL_2 = CARRERA.CLASIFICACION.NIVEL.2,
    MODALIDAD = MODALIDAD,
    JORNADA = JORNADA,
    TIPO_PLAN_CARRERA = TIPO.DE.PLAN.DE.LA.CARRERA,
    DURACION_ESTUDIO_CARRERA = DURACION.ESTUDIO.CARRERA,
    DURACION_TOTAL_CARRERA = DURACION.TOTAL.DE.LA.CARRERA,
    CODIGO_CARRERA = CODIGO.CARRERA,
    TOTAL_RANGO_EDAD = TOTAL.RANGO.EDAD,
    RANGO_15_A_19_ANNIOS = RANGO.DE.EDAD.15.A.19.AÑOS,
    RANGO_20_A_24_ANNIOS = RANGO.DE.EDAD.20.A.24.AÑOS,
    RANGO_25_A_29_ANNIOS = RANGO.DE.EDAD.25.A.29.AÑOS,
    RANGO_30_A_34_ANNIOS = RANGO.DE.EDAD.30.A.34.AÑOS,
    RANGO_35_A_39_ANNIOS = RANGO.DE.EDAD.35.A.39.AÑOS,
    RANGO_40_Y_MAS_ANNIOS = RANGO.DE.EDAD.40.Y.MAS.AÑOS,
    RANGO_SIN_INFORMACION = RANGO.DE.EDAD.SIN.INFORMACION,
    PROMEDIO_EDAD_CARRERA = PROMEDIO.EDAD.CARRERA,
    PROMEDIO_EDAD_MUJER = PROMEDIO.EDAD.MUJER,
    PROMEDIO_EDAD_HOMBRE = PROMEDIO.EDAD.HOMBRE...........
  )

# Corregir PROMEDIO_EDAD_HOMBRE
datos = datos %>%
  mutate(
    PROMEDIO_EDAD_HOMBRE = gsub(",+$", "", PROMEDIO_EDAD_HOMBRE),
    PROMEDIO_EDAD_HOMBRE = gsub(",", ".", PROMEDIO_EDAD_HOMBRE),
    PROMEDIO_EDAD_CARRERA = gsub(",", ".", as.character(PROMEDIO_EDAD_CARRERA)),
    PROMEDIO_EDAD_MUJER = gsub(",", ".", as.character(PROMEDIO_EDAD_MUJER))
  )

# Modificar columna ANNIO
datos = datos %>%
  mutate(ANNIO = gsub("TIT_", "", ANNIO))

# Reemplazar valores vacíos por 0
datos = datos %>%
  mutate(across(everything(), ~replace(., is.na(.) | . == "", "0")))

# Convertir columnas numéricas
datos = datos %>%
  mutate(
    ANNIO = as.numeric(ANNIO),
    TOTAL_TITULADOS = as.numeric(TOTAL_TITULADOS),
    TITULADOS_MUJERES_POR_PROGRAMA = as.numeric(TITULADOS_MUJERES_POR_PROGRAMA),
    TITULADOS_HOMBRES_POR_PROGRAMA = as.numeric(TITULADOS_HOMBRES_POR_PROGRAMA),
    PROMEDIO_EDAD_CARRERA = as.numeric(PROMEDIO_EDAD_CARRERA),
    PROMEDIO_EDAD_MUJER = as.numeric(PROMEDIO_EDAD_MUJER),
    PROMEDIO_EDAD_HOMBRE = as.numeric(PROMEDIO_EDAD_HOMBRE)
  )

# Eliminar columnas innecesarias
datos = datos %>%
  select(-CODIGO_INSTITUCION, -CODIGO_CARRERA, -RANGO_SIN_INFORMACION)

# Guardar DataFrame limpio
write.csv(datos, "/Users/sebita/Developer/Mineria-Datos/evalacion/archivo_limpio_sebastian_bravo.csv", row.names = FALSE)


# PARTE II - ANÁLISIS Y VISUALIZACIÓN

dir.create("graficos", showWarnings = FALSE)

# PREGUNTA 1
tabla_1 = datos %>%
  filter(ANNIO > 0) %>%
  group_by(ANNIO) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(ANNIO)

grafico_1 = ggplot(tabla_1, aes(x = ANNIO, y = Total_Titulados)) +
  geom_line(color = "#2C5E8B", linewidth = 1.2) +
  geom_point(color = "#2C5E8B", size = 3) +
  geom_area(fill = "#2C5E8B", alpha = 0.2) +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Evolución de Titulados en Educación Superior (2007-2020)",
       x = "Año", y = "Número de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        panel.grid.minor = element_blank())
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/01_titulados_por_anio.png", grafico_1, width = 10, height = 6, dpi = 300)

# PREGUNTA 2
tabla_2 = datos %>%
  group_by(REGION) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(desc(Total_Titulados)) %>%
  head(10)

grafico_2 = ggplot(tabla_2, aes(x = reorder(REGION, Total_Titulados), y = Total_Titulados)) +
  geom_col(fill = "#E63946", alpha = 0.8) +
  coord_flip() +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Top 10 Regiones con Más Titulados (2007-2020)",
       x = "", y = "Total de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        axis.text.y = element_text(size = 9))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/02_top10_regiones.png", grafico_2, width = 10, height = 6, dpi = 300)

# PREGUNTA 3
top_5_regiones = datos %>%
  group_by(REGION) %>%
  summarise(Total = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(desc(Total)) %>%
  head(5) %>%
  pull(REGION)

tabla_3 = datos %>%
  filter(REGION %in% top_5_regiones & ANNIO > 0) %>%
  group_by(ANNIO, REGION) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop')

grafico_3 = ggplot(tabla_3, aes(x = ANNIO, y = Total_Titulados, color = REGION, group = REGION)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Evolución de Titulados en las Top 5 Regiones (2007-2020)",
       x = "Año", y = "Número de Titulados", color = "Región",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        legend.position = "right")
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/03_evolucion_top5_regiones.png", grafico_3, width = 12, height = 6, dpi = 300)

# PREGUNTA 4
tabla_4 = datos %>%
  summarise(Mujeres = sum(TITULADOS_MUJERES_POR_PROGRAMA, na.rm = TRUE),
            Hombres = sum(TITULADOS_HOMBRES_POR_PROGRAMA, na.rm = TRUE)) %>%
  pivot_longer(cols = c(Mujeres, Hombres), names_to = "Genero", values_to = "Total_Titulados") %>%
  mutate(Porcentaje = round(Total_Titulados / sum(Total_Titulados) * 100, 2))

grafico_4 = ggplot(tabla_4, aes(x = "", y = Total_Titulados, fill = Genero)) +
  geom_col(width = 1) +
  coord_polar("y", start = 0) +
  geom_text(aes(label = paste0(Porcentaje, "%")), position = position_stack(vjust = 0.5),
            color = "white", size = 6, fontface = "bold") +
  labs(title = "Distribución de Titulados por Género (2007-2020)", fill = "Género",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_void() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5)) +
  scale_fill_manual(values = c("Mujeres" = "#FF6B9D", "Hombres" = "#4A90E2"))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/04_distribucion_genero.png", grafico_4, width = 8, height = 6, dpi = 300)

# PREGUNTA 5
tabla_5 = datos %>%
  filter(ANNIO > 0) %>%
  group_by(ANNIO) %>%
  summarise(Mujeres = sum(TITULADOS_MUJERES_POR_PROGRAMA, na.rm = TRUE),
            Hombres = sum(TITULADOS_HOMBRES_POR_PROGRAMA, na.rm = TRUE), .groups = 'drop') %>%
  pivot_longer(cols = c(Mujeres, Hombres), names_to = "Genero", values_to = "Total_Titulados")

grafico_5 = ggplot(tabla_5, aes(x = ANNIO, y = Total_Titulados, color = Genero, group = Genero)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Evolución de Titulados por Género (2007-2020)",
       x = "Año", y = "Número de Titulados", color = "Género",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        legend.position = "bottom") +
  scale_color_manual(values = c("Mujeres" = "#FF6B9D", "Hombres" = "#4A90E2"))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/05_comparacion_genero_anual.png", grafico_5, width = 10, height = 6, dpi = 300)

# PREGUNTA 6
tabla_6 = datos %>%
  group_by(NOMBRE_INSTITUCION) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(desc(Total_Titulados)) %>%
  head(15)

grafico_6 = ggplot(tabla_6, aes(x = reorder(NOMBRE_INSTITUCION, Total_Titulados), y = Total_Titulados)) +
  geom_col(fill = "#2E86AB") +
  coord_flip() +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Top 15 Instituciones con Más Titulados (2007-2020)",
       x = "", y = "Total de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        axis.text.y = element_text(size = 8))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/06_top15_instituciones.png", grafico_6, width = 10, height = 8, dpi = 300)

# PREGUNTA 7
tabla_7 = datos %>%
  group_by(NOMBRE_SEDE) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(desc(Total_Titulados)) %>%
  head(15)

grafico_7 = ggplot(tabla_7, aes(x = reorder(NOMBRE_SEDE, Total_Titulados), y = Total_Titulados)) +
  geom_col(fill = "#A23B72") +
  coord_flip() +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Top 15 Sedes con Más Titulados (2007-2020)",
       x = "", y = "Total de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        axis.text.y = element_text(size = 8))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/07_top15_sedes.png", grafico_7, width = 10, height = 8, dpi = 300)

# PREGUNTA 8
tabla_8 = datos %>%
  filter(!is.na(AREA_CONOCIMIENTO) & AREA_CONOCIMIENTO != "" & AREA_CONOCIMIENTO != "0") %>%
  group_by(AREA_CONOCIMIENTO) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(desc(Total_Titulados))

grafico_8 = ggplot(tabla_8, aes(x = reorder(AREA_CONOCIMIENTO, Total_Titulados), y = Total_Titulados)) +
  geom_col(fill = "#F18F01") +
  coord_flip() +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Distribución de Titulados por Área del Conocimiento (2007-2020)",
       x = "", y = "Total de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        axis.text.y = element_text(size = 9))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/08_areas_conocimiento.png", grafico_8, width = 10, height = 8, dpi = 300)

# PREGUNTA 9
tabla_9 = datos %>%
  group_by(NOMBRE_CARRERA) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  arrange(desc(Total_Titulados)) %>%
  head(20)

grafico_9 = ggplot(tabla_9, aes(x = reorder(NOMBRE_CARRERA, Total_Titulados), y = Total_Titulados)) +
  geom_col(fill = "#06A77D") +
  coord_flip() +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Top 20 Carreras con Más Titulados (2007-2020)",
       x = "", y = "Total de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14, hjust = 0.5),
        axis.text.y = element_text(size = 7))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/09_top20_carreras.png", grafico_9, width = 10, height = 10, dpi = 300)

# PREGUNTA 10
nivel_1 = datos %>%
  filter(!is.na(CLASIFICACION_NIVEL_1) & CLASIFICACION_NIVEL_1 != "" & CLASIFICACION_NIVEL_1 != "0") %>%
  group_by(CLASIFICACION_NIVEL_1) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  mutate(Nivel = "Nivel 1", Categoria = CLASIFICACION_NIVEL_1) %>%
  select(Nivel, Categoria, Total_Titulados)

nivel_2 = datos %>%
  filter(!is.na(CLASIFICACION_NIVEL_2) & CLASIFICACION_NIVEL_2 != "" & CLASIFICACION_NIVEL_2 != "0") %>%
  group_by(CLASIFICACION_NIVEL_2) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  mutate(Nivel = "Nivel 2", Categoria = CLASIFICACION_NIVEL_2) %>%
  select(Nivel, Categoria, Total_Titulados)

nivel_3 = datos %>%
  filter(!is.na(CLASIFICACION_NIVEL_3) & CLASIFICACION_NIVEL_3 != "" & CLASIFICACION_NIVEL_3 != "0") %>%
  group_by(CLASIFICACION_NIVEL_3) %>%
  summarise(Total_Titulados = sum(TOTAL_TITULADOS, na.rm = TRUE), .groups = 'drop') %>%
  mutate(Nivel = "Nivel 3", Categoria = CLASIFICACION_NIVEL_3) %>%
  select(Nivel, Categoria, Total_Titulados)

tabla_10 = bind_rows(nivel_1, nivel_2, nivel_3) %>%
  filter(Total_Titulados > 0)

grafico_10 = ggplot(tabla_10, aes(x = Categoria, y = Total_Titulados, fill = Categoria)) +
  geom_col(show.legend = FALSE) +
  facet_wrap(~ Nivel, scales = "free_x", ncol = 3) +
  scale_y_continuous(labels = label_comma()) +
  labs(title = "Titulados por Clasificación de Institución (Niveles 1, 2 y 3)",
       x = "Categoría de Clasificación", y = "Total de Titulados",
       caption = "Fuente: Elaboración propia, datos de titulados 2007-2020") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 16, hjust = 0.5),
        axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5, size = 10),
        axis.text.y = element_text(size = 11),
        axis.title.x = element_text(size = 12, margin = margin(t = 15)),
        axis.title.y = element_text(size = 12, margin = margin(r = 15)),
        strip.text = element_text(face = "bold", size = 12),
        panel.spacing = unit(1.5, "lines"),
        plot.margin = margin(10, 10, 10, 10))
ggsave("/Users/sebita/Developer/Mineria-Datos/evalacion/graficos/10_clasificacion_instituciones.png", grafico_10, width = 18, height = 8, dpi = 300)
