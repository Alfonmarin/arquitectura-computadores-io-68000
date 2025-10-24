# 🧮 Arquitectura de Computadores – Proyecto de Entrada/Salida en Ensamblador

## 🧩 Descripción general
Proyecto realizado en lenguaje **ensamblador 68000**, dentro de la asignatura **Arquitectura de Computadores (ETSIINF-UPM)**.  
El objetivo fue **programar un sistema completo de Entrada/Salida (E/S)** capaz de gestionar **interrupciones, buffers circulares y transmisión dúplex** en las líneas A y B del DUART (Dual Universal Asynchronous Receiver/Transmitter).

El trabajo incluyó la implementación de las rutinas **INIT**, **RTI**, **SCAN**, **PRINT**, y las funciones auxiliares de lectura y escritura de buffers (`LEECAR`, `ESCCAR`), probadas en el simulador del entorno virtual de la asignatura.

---

## 🎯 Objetivos principales
- Programar rutinas de **entrada/salida asíncrona** mediante interrupciones.  
- Implementar **buffers circulares** para transmisión y recepción.  
- Gestionar el **control del DUART** y las máscaras de interrupción.  
- Desarrollar subrutinas en ensamblador estructurado y modular.  
- Verificar el funcionamiento con el simulador del procesador 68000.

---

## 🧱 Estructura del proyecto
| Archivo | Descripción |
|----------|-------------|
| **`es_int.s`** | Código principal del proyecto. Contiene las rutinas `INIT`, `RTI`, `SCAN`, `PRINT` y el flujo de ejecución con el programa de prueba. |
| **`bib_aux.s`** | Biblioteca auxiliar con subrutinas de gestión de buffers (`LEECAR`, `ESCCAR`, `INI_BUFS`). |
| **`memoria.pdf`** | Memoria final con diagramas de flujo, descripción de subrutinas y comentarios sobre el desarrollo y pruebas. |

---

## ⚙️ Tecnologías y herramientas
- **Lenguaje:** Ensamblador 68000  
- **Entorno:** Simulador 68000 (escritorio virtual ETSIINF-UPM)  
- **Periféricos simulados:** DUART (líneas A y B)  
- **Técnicas:** Interrupciones, buffers circulares, manejo de registros, control del flujo mediante RTI  

---

## 🧮 Principales rutinas implementadas
| Subrutina | Función principal |
|------------|------------------|
| **INIT** | Configura el DUART, activa interrupciones y prepara los buffers de transmisión y recepción. |
| **RTI** | Atiende interrupciones: determina si son de recepción o transmisión y gestiona el envío/recepción de caracteres. |
| **SCAN** | Lee caracteres del dispositivo y los copia al buffer especificado. |
| **PRINT** | Escribe caracteres en el buffer de transmisión y los envía al dispositivo. |
| **LEECAR / ESCCAR** | Subrutinas auxiliares para leer/escribir en buffers circulares. |
| **INI_BUFS** | Inicializa punteros y memoria de buffers. |

---

## 🕓 Dedicación y aprendizajes
> Tiempo total invertido: **~40 horas**, incluyendo depuración y pruebas.  
>  
> El proyecto permitió afianzar los conocimientos sobre **arquitectura del procesador 68000**, **manejo de interrupciones** y **programación de bajo nivel**, mejorando la comprensión del funcionamiento real de los sistemas embebidos.


