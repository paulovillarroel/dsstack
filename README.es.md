# dsstack

[English](README.md) · Español

Mi stack de ciencia de datos: el recorrido de una pregunta hasta un resultado aprobado, con un agente de IA que hace el trabajo y una persona que decide.

**Mapa interactivo: https://paulovillarroel.github.io/dsstack/?lang=es**

[![Mapa de dsstack: seis etapas unidas por flechas, de Pregunta a Entrega](dsstack.es.png)](https://paulovillarroel.github.io/dsstack/?lang=es)

## Las seis etapas

| Etapa | Qué pasa | Qué decide la persona |
|---|---|---|
| Pregunta | Qué quieres saber y qué esperas encontrar | ¿Cuánto control tiene el agente? |
| Datos | Carga, primera mirada y comprobaciones de calidad | |
| Exploración | Limpieza, cruces, gráficos y valores raros | ¿Quiénes entran? |
| Análisis | Método, modelo, supuestos y sensibilidad | ¿Cambia el método? |
| Revisión | Comprobaciones, un segundo agente y el registro | ¿Qué concluyes? |
| Entrega | Script, informe y repetición desde cero | ¿Sale? |

En el mapa, cada tarjeta indica quién actúa (persona, agente o Corral) y abre una ficha con el detalle, casi siempre con un ejemplo.

## Con qué se hace

[Corral](https://corral-term.dev) es un entorno de ciencia de datos para la terminal. La persona y el agente comparten la misma sesión de R o Python, con SQL sobre DuckDB. Corral aplica las reglas, guarda el registro de lo que corrió y revisa antes de entregar.

El mapa usa comandos de Corral 0.4.12. La excepción es `corral decide`, marcado como «Próxima versión».

## Uso local

Es una sola página, sin instalación ni compilación. Descarga el repositorio y abre `index.html`. Los textos están en la constante `TEXT`, dentro del mismo archivo, en inglés y en español.

## Créditos

La idea de dibujar un stack como mapa viene de pstack, de [poteto](https://x.com/poteto), y del [mapa de pstack](https://erictechpro.github.io/super-board/pstack/) de Eric Tech.
