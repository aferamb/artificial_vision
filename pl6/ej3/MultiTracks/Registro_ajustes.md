# Registro de ajustes del ejercicio 3

Las pruebas usan MATLAB R2026a y los vídeos completos, con 531 fotogramas de `visiontraffic.avi` y 600 de `atrium.mp4`. En el detector de fondo se conservó el GMM de la plantilla. Primero varié el área y la morfología. Después probé los parámetros de seguimiento con las detecciones ya calculadas. Las pruebas YOLO usan YOLOv4-tiny, las cajas de la clase `person` y el centro de cada caja como medida de Kalman.

## Resultados seleccionados

| Prueba | Detecciones | ID creados | ID con ≤4 medidas | ID con ≥15 medidas | Recuperaciones | Salto P95 (px) | Salto máximo (px) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Tráfico con GMM, área 750 | 544 | 7 | 0 | 7 | 0 | 10,37 | 13,43 |
| Atrio con GMM, área 550 y apertura de radio 2 | 727 | 11 | 1 | 8 | 11 | 7,46 | 28,89 |
| Atrio con YOLO, umbral 0,25 | 490 | 19 | 9 | 5 | 24 | 7,57 | 17,67 |

Una recuperación es una nueva medida para un ID que llevaba uno o más fotogramas sin detección. Los saltos se miden entre centroides observados en dos fotogramas consecutivos del mismo ID. El P95 es el valor por debajo del que cae aproximadamente el 95 % de esos desplazamientos. Se contaron también los saltos de más de 30 píxeles para revisar sus fotogramas. Los recuentos se complementan con la inspección de los ID sobre el vídeo.

## Decisiones de detección

- **Tráfico.** Con áreas 350 y 500 apareció un ID corto adicional. El área 750 mantuvo siete recorridos continuos. El área 1000 perdió detecciones y volvió a crear un ID corto. Los cierres de radio 2 produjeron saltos de hasta 40,31 píxeles. Con 750 y sin morfología, el ID 3 conserva 105 medidas consecutivas entre los fotogramas 158 y 262.
- **Atrio con GMM.** Con área 120 y sin morfología aparecieron 45 ID, de los que 22 fueron cortos. Con área 450 y sin morfología quedaron 11 ID y dos saltos por encima de 30 píxeles. La combinación de área 550 y apertura de radio 2 conserva ocho ID largos y deja el máximo en 28,89 píxeles. Se pierden algunas medidas al entrar o salir de las oclusiones. Con área 750 y sin morfología se obtienen siete ID largos.
- **Atrio con YOLO.** Se probaron los umbrales 0,25, 0,35, 0,45, 0,55 y 0,65. Con 0,25, las primeras dos personas conservan ID distintos. Se ve el ID 1 en el fotograma 114 y el ID 3 en el 150. Con 0,45 y 0,55 el detector deja huecos en esa zona y el mismo ID se reutiliza para la segunda persona. El 0,25 conserva más medidas de las personas visibles y también admite más detecciones breves. Alrededor del árbol puede cambiar el ID al reaparecer una persona.

## Decisiones de seguimiento

| Parámetro | Valor final | Qué se observó en la prueba |
|---|---|---|
| `costOfNonAssignment` | 20 | Con área 450 sin apertura, el coste 12 partió un recorrido del atrio de 184 medidas en dos de 170 y 14. En las configuraciones finales de fondo, 20 y 30 dieron el mismo resultado. |
| `invisibleForTooLong` | 10 | Con 5 aumentaron los ID del atrio con apertura de 11 a 13 y los de YOLO de 19 a 25. Con 16, dos coches de tráfico que se observaban con ID distintos quedaron asociados a una sola trayectoria. |
| `ageThreshold` | 8 | En YOLO, con edad 14 aparecieron 27 ID, 16 de ellos cortos. Con 8 fueron 19 y 9. El valor 4 deja pasar antes las trayectorias jóvenes al visor. |
| `visibilityThreshold` | 0,60 | Subir a 0,80 elevó de 11 a 13 los ID del atrio con apertura y de 19 a 26 los de YOLO. Bajar a 0,35 mantuvo las trayectorias largas en estas pruebas. Se usó un umbral intermedio común. |
| `MotionModel` | `ConstantVelocity` | El cambio a aceleración constante dio los mismos recuentos y desplazamientos en las tres configuraciones finales al mantener los demás parámetros. |

La demostración del segundo Live Script conserva el umbral 0,45 del profesor. En el seguimiento se aplica el 0,25 elegido en la prueba. Si MATLAB tiene instalado el complemento se carga el detector de forma normal. Si falta, se cargan los pesos oficiales de la versión ligera, que se guardan en la carpeta temporal de MATLAB. [Modelos publicados por MathWorks](https://github.com/matlab-deep-learning/pretrained-yolo-v4)

## Registro numérico

Cada fila recoge una ejecución del seguimiento. Las columnas `Cortas` y `Largas` corresponden a los umbrales de 4 y 15 medidas de la tabla anterior. `NaN` indica un ajuste que no se usa en ese detector.

<details>
<summary>Ver los ensayos en CSV</summary>


```csv
Serie,Video,Area,Operacion,Radio,UmbralYOLO,Coste,Ausencia,Edad,Visibilidad,Modelo,Detecciones,IDs,Cortas,Largas,Recuperaciones,P95_px,Max_px,Saltos_mayores_30
Detector GMM,visiontraffic.avi,350,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,568,8,1,7,0,10.35,15.56,0
Detector GMM,visiontraffic.avi,500,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,558,8,1,7,0,10.40,15.56,0
Detector GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Detector GMM,visiontraffic.avi,1000,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,523,8,1,7,0,10.46,13.43,0
Detector GMM,visiontraffic.avi,500,cierre,2,NaN,30,10,8,0.60,ConstantVelocity,557,8,1,7,0,10.20,40.31,2
Detector GMM,visiontraffic.avi,750,cierre,2,NaN,30,10,8,0.60,ConstantVelocity,545,7,0,7,0,10.21,40.31,2
Detector GMM,atrium.mp4,120,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,1105,45,22,15,17,7.20,46.80,8
Detector GMM,atrium.mp4,250,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,896,24,10,10,7,6.99,31.07,2
Detector GMM,atrium.mp4,450,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Detector GMM,atrium.mp4,750,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,665,9,1,7,10,6.81,31.07,2
Detector GMM,atrium.mp4,250,cierre,2,NaN,30,10,8,0.60,ConstantVelocity,968,28,14,9,10,7.18,50.56,4
Detector GMM,atrium.mp4,450,cierre,2,NaN,30,10,8,0.60,ConstantVelocity,848,14,4,9,5,6.83,32.33,3
Apertura GMM,atrium.mp4,350,apertura,1,NaN,20,10,8,0.60,ConstantVelocity,819,14,4,8,7,7.02,32.89,2
Apertura GMM,atrium.mp4,450,apertura,1,NaN,20,10,8,0.60,ConstantVelocity,788,13,4,8,10,6.82,30.46,1
Apertura GMM,atrium.mp4,450,apertura,2,NaN,20,10,8,0.60,ConstantVelocity,770,15,5,9,7,7.74,35.01,1
Apertura GMM,atrium.mp4,450,apertura,3,NaN,20,10,8,0.60,ConstantVelocity,752,17,6,8,10,8.89,28.11,0
Apertura GMM,atrium.mp4,550,apertura,2,NaN,20,10,8,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,10,8,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,10,8,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,12,10,8,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,12,10,8,0.60,ConstantVelocity,807,12,2,8,4,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,12,10,8,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,20,10,8,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,20,10,8,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,20,10,8,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,55,10,8,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,55,10,8,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,55,10,8,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,5,8,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,5,8,0.60,ConstantVelocity,807,14,2,10,2,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,5,8,0.60,ConstantVelocity,727,13,2,9,9,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,16,8,0.60,ConstantVelocity,544,6,0,6,1,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,16,8,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,16,8,0.60,ConstantVelocity,727,10,1,7,12,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,4,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,10,4,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,10,4,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,14,0.60,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,10,14,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,10,14,0.60,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,8,0.35,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,10,8,0.35,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,10,8,0.35,ConstantVelocity,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,8,0.80,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,10,8,0.80,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,10,8,0.80,ConstantVelocity,727,13,3,8,9,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,30,10,8,0.60,ConstantAcceleration,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,30,10,8,0.60,ConstantAcceleration,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,30,10,8,0.60,ConstantAcceleration,727,11,1,8,11,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,20,16,8,0.60,ConstantVelocity,544,6,0,6,1,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,20,16,8,0.60,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,20,16,8,0.60,ConstantVelocity,727,10,1,7,12,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,20,10,14,0.80,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,20,10,14,0.80,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,20,10,14,0.80,ConstantVelocity,727,13,3,8,9,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,20,16,14,0.80,ConstantVelocity,544,6,0,6,1,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,20,16,14,0.80,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,20,16,14,0.80,ConstantVelocity,727,12,3,7,10,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,20,16,14,0.80,ConstantAcceleration,544,6,0,6,1,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,20,16,14,0.80,ConstantAcceleration,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,20,16,14,0.80,ConstantAcceleration,727,12,3,7,10,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,20,16,14,0.70,ConstantVelocity,544,6,0,6,1,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,20,16,14,0.70,ConstantVelocity,807,11,2,8,5,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,20,16,14,0.70,ConstantVelocity,727,12,2,7,10,7.46,28.89,0
Seguimiento GMM,visiontraffic.avi,750,ninguna,0,NaN,15,16,14,0.70,ConstantVelocity,544,7,0,7,0,10.37,13.43,0
Seguimiento GMM,atrium.mp4,450,ninguna,0,NaN,15,16,14,0.70,ConstantVelocity,807,12,2,8,4,6.92,31.07,2
Seguimiento GMM,atrium.mp4,550,apertura,2,NaN,15,16,14,0.70,ConstantVelocity,727,12,2,7,10,7.46,28.89,0
Umbral YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,10,8,0.60,ConstantVelocity,490,19,9,5,24,7.57,17.67,0
Umbral YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,10,8,0.60,ConstantVelocity,435,19,11,5,16,7.59,17.67,0
Umbral YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,10,8,0.60,ConstantVelocity,405,15,9,4,17,7.52,16.99,0
Umbral YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,10,8,0.60,ConstantVelocity,374,12,7,4,20,7.21,12.66,0
Umbral YOLO,atrium.mp4,NaN,ninguna,0,0.65,20,10,8,0.60,ConstantVelocity,344,8,4,4,30,7.18,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,12,10,8,0.60,ConstantVelocity,435,19,11,5,16,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,30,10,8,0.60,ConstantVelocity,435,19,11,5,16,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,55,10,8,0.60,ConstantVelocity,435,18,11,5,17,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,5,8,0.60,ConstantVelocity,435,19,11,5,16,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,16,8,0.60,ConstantVelocity,435,17,10,5,18,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,10,4,0.60,ConstantVelocity,435,16,7,5,19,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,10,14,0.60,ConstantVelocity,435,19,11,5,16,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,10,8,0.35,ConstantVelocity,435,18,10,5,17,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,10,8,0.80,ConstantVelocity,435,20,12,5,15,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.35,20,10,8,0.60,ConstantAcceleration,435,18,11,5,17,7.59,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,12,10,8,0.60,ConstantVelocity,405,16,9,5,16,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,30,10,8,0.60,ConstantVelocity,405,14,9,4,18,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,55,10,8,0.60,ConstantVelocity,405,14,9,4,18,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,5,8,0.60,ConstantVelocity,405,18,9,7,14,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,16,8,0.60,ConstantVelocity,405,13,7,4,19,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,10,4,0.60,ConstantVelocity,405,15,8,5,17,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,10,14,0.60,ConstantVelocity,405,15,9,4,17,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,10,8,0.35,ConstantVelocity,405,14,7,5,18,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,10,8,0.80,ConstantVelocity,405,18,12,4,14,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.45,20,10,8,0.60,ConstantAcceleration,405,14,9,4,18,7.52,16.99,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,12,10,8,0.60,ConstantVelocity,374,12,7,4,20,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,30,10,8,0.60,ConstantVelocity,374,10,6,4,22,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,55,10,8,0.60,ConstantVelocity,374,10,6,4,22,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,5,8,0.60,ConstantVelocity,374,16,8,7,16,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,16,8,0.60,ConstantVelocity,374,11,6,4,21,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,10,4,0.60,ConstantVelocity,374,12,6,5,20,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,10,14,0.60,ConstantVelocity,374,12,7,4,20,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,10,8,0.35,ConstantVelocity,374,12,6,5,20,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,10,8,0.80,ConstantVelocity,374,14,9,4,18,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.55,20,10,8,0.60,ConstantAcceleration,374,10,6,4,22,7.21,12.66,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,12,10,8,0.60,ConstantVelocity,490,19,9,5,24,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,30,10,8,0.60,ConstantVelocity,490,19,9,5,24,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,55,10,8,0.60,ConstantVelocity,490,18,9,5,25,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,5,8,0.60,ConstantVelocity,490,25,13,5,18,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,16,8,0.60,ConstantVelocity,490,18,9,5,25,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,10,4,0.60,ConstantVelocity,490,17,7,5,26,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,10,14,0.60,ConstantVelocity,490,27,16,6,16,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,10,8,0.35,ConstantVelocity,490,17,7,5,26,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,10,8,0.80,ConstantVelocity,490,26,17,5,17,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,10,8,0.60,ConstantAcceleration,490,19,9,5,24,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,24,8,0.60,ConstantVelocity,490,17,9,5,26,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,20,12,8,0.60,ConstantVelocity,490,18,9,5,25,7.57,17.67,0
Seguimiento YOLO,atrium.mp4,NaN,ninguna,0,0.25,12,24,8,0.60,ConstantVelocity,490,17,9,5,26,7.57,17.67,0
```

</details>
