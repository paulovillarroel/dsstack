# dsstack

[English](README.md) · Español

Mi stack de ciencia de datos: el recorrido de una pregunta hasta un resultado aprobado, con un agente de IA que hace el trabajo y una persona que decide.

**Mapa interactivo: https://paulovillarroel.github.io/dsstack/?lang=es**

[![Mapa de dsstack: seis etapas unidas por flechas, de Pregunta a Entrega](dsstack.es.png)](https://paulovillarroel.github.io/dsstack/?lang=es)

## Por qué la ciencia de datos necesita su propio stack

Cuando un programa falla, casi siempre se nota: una prueba no pasa, una página no carga. Cuando un análisis falla, igual entrega un número. Un filtro que deja fuera a quienes no debía, un cruce que repite filas o un mes con la mitad de los datos dan un resultado tan ordenado como el correcto.

La respuesta depende además de elecciones que personas cuidadosas harían de otra manera. En [un estudio](https://doi.org/10.1177/2515245917747646), 29 equipos recibieron los mismos datos y la misma pregunta, y sus estimaciones fueron de 0,89 a 2,93 (razones de odds, donde 1 es sin efecto). En aprendizaje automático, [una revisión](https://doi.org/10.1016/j.patter.2023.100804) encontró fuga de datos en 17 áreas, con 294 artículos afectados.

[pstack](https://github.com/cursor/plugins/tree/main/pstack), [gstack](https://github.com/garrytan/gstack) y [superpowers](https://github.com/obra/superpowers) se hicieron para construir software, y varios de sus hábitos sirven aquí, como pedir pruebas de que algo funciona. dsstack empieza donde la prueba tiene que salir de los datos.

| | Stack de software | Stack de ciencia de datos |
|---|---|---|
| Parte de | una función o un error | una pregunta |
| Un error se ve como | una prueba que falla, una caída | un número creíble |
| Correcto significa | hace lo que dice la especificación | responde la pregunta, con sus límites a la vista |
| La evidencia | pruebas que pasan | comprobaciones de los datos, supuestos revisados, la cifra calculada por otra vía |
| La revisión mira | el cambio en el código | las elecciones: quiénes entran, el denominador, el método |
| Lo que sale | código que sigue corriendo | un resultado atado a sus datos y a su script |
| La persona decide | el diseño y el merge | quiénes entran, el método, la conclusión |

## Las skills

| Etapa | Skill | Qué deja | Qué decide la persona |
|---|---|---|---|
| Todas | [`dsstack`](skills/dsstack/SKILL.md) | el recorrido, a la medida de la pregunta | |
| Pregunta | [`ds-question`](skills/ds-question/SKILL.md) | una pregunta clara y lo que esperas | ¿Cuánto control tiene el agente? |
| Datos | [`ds-data`](skills/ds-data/SKILL.md) | tablas con sus llaves, rangos y vacíos revisados | |
| Exploración | [`ds-explore`](skills/ds-explore/SKILL.md) | una población definida | ¿Quiénes entran? |
| Análisis | [`ds-analyze`](skills/ds-analyze/SKILL.md) | un resultado con su evidencia | ¿Cambia el método? |
| Revisión | [`ds-review`](skills/ds-review/SKILL.md) | reparos resueltos y límites a la vista | ¿Qué concluyes? |
| Entrega | [`ds-deliver`](skills/ds-deliver/SKILL.md) | un resultado que se repite desde cero | ¿Sale? |

Las skills están en inglés y el agente te responde en tu idioma. Sirven para R, Python y SQL.

## Cómo se usa

En Claude Code, instala el plugin:

```
/plugin install dsstack --marketplace paulovillarroel/dsstack
```

Después haz tu pregunta, o llama a la skill por su nombre:

```
/dsstack:dsstack ¿Empeoraron este año las esperas en urgencia?
```

### Otros agentes

| Agente | Instalar | Actualizar |
|---|---|---|
| Claude Code | la línea de arriba | `claude plugin update dsstack@dsstack` |
| Antigravity | `agy plugin install https://github.com/paulovillarroel/dsstack` | la misma línea |
| Gemini CLI | `gemini extensions install https://github.com/paulovillarroel/dsstack` | `gemini extensions update dsstack` |
| Codex, Cursor, GitHub Copilot, OpenCode y otros | `gh skill install paulovillarroel/dsstack --all --scope user --agent codex` | `gh skill update --all` |

La última fila usa [GitHub CLI](https://cli.github.com), donde `gh skill` está en versión preliminar. Cambia `codex` por `cursor`, `github-copilot`, `opencode` o cualquier agente de `gh skill install --help`. Sin `--scope user`, las skills quedan en el proyecto actual.

Los cambios de cada versión están en el [changelog](CHANGELOG.md), en inglés.

## ¿Sirve de algo?

En uno de los tres [casos de prueba](evals/README.md), mucho: un hospital pasa de minutos a horas y otro deja de reportar. Ahí Haiku 5.5 acertó 11 de 13 respuestas con dsstack y 0 de 12 sin él. En los otros dos no hubo una diferencia clara, y Sonnet 5.6 acertó por su cuenta. Los datos, las preguntas y los límites de la prueba están en [`evals`](evals/README.md) (en inglés).

## Con Corral o sin él

[Corral](https://corral-term.dev) es un entorno de ciencia de datos para la terminal. La persona y el agente comparten la misma sesión de R o Python, con SQL sobre DuckDB. Corral aplica las reglas, guarda el registro de lo que corrió y revisa antes de entregar. Las skills no lo necesitan: usan el R, Python o SQL que ya tienes. Con Corral abierto, trabajan en esa sesión compartida.

Los comandos del mapa son los de Corral 0.5.0.

El mapa es una sola página, `index.html`, sin nada que compilar. Sus textos están en la constante `TEXT`, en inglés y en español.

## Créditos

La idea de dibujar un stack como mapa viene de pstack, de [poteto](https://x.com/poteto), y del [mapa de pstack](https://erictechpro.github.io/super-board/pstack/) de Eric Tech.

## Licencia

[MIT](LICENSE).
