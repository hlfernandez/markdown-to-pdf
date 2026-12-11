# Ficha de defensa — Sistema de exemplo

::: {.subtitle}
Exemplo de ficha · md2pdf · tema `ficha`
:::

## Datos do sistema

::: {.datos}
| Campo | Contido |
|---|---|
| **Dominio** | Exemplo / demostración |
| **Problema / solución** | Como explicar un sistema real cunha ficha compacta que permita avaliar e tomar notas durante unha defensa |
| **Pregunta guía** | Que información esencial necesita o profesorado para conducir a defensa sen perder o fío do sistema? |
| **Referencias** | [1] Documentación de exemplo · [2] Artigo de exemplo |
| **Vídeo obrigatorio** | Non |
:::

::: {.aviso}
**Estrutura esperada**: problema e contexto · solución e análise (estilos, topoloxía e datos) · características e *trade-offs* · leccións · pregunta guía.
:::

## Información esencial

### Contexto e escala

Sistema de exemplo cunha soa aplicación, un equipo pequeno e unha carga moderada. A ficha resume o contexto necesario para situalo antes de entrar no análise arquitectónico.

### Arquitectura e evolución

- Punto de partida: aplicación monolítica en capas, cunha única base de datos.
- Evolución: separación de responsabilidades e extracción selectiva de compoñentes.
- A migración non implica cambiar de estilo automaticamente: primeiro fanse explícitas as fronteiras.

### Estilos e topoloxía

- **Layered + Modular Monolith** como punto de partida.
- Un só *quantum*: a base de datos compartida mantén o acoplamento.
- Servizos de apoio (caché, busca) non son descomposición do dominio.

### Características impulsoras

::: {.caracteristicas}
| Característica | Tipo | Evidencia |
|---|:--:|---|
| Rendemento | OP | Caché e consultas optimizadas |
| Dispoñibilidade | OP | Réplicas e *failover* |
| Mantibilidade | ES | Fronteiras por dominio |
| Coste | CL | Poucos servizos e infraestrutura simple |
:::

### Tácticas e *trade-offs*

- **Escalar verticalmente antes que horizontalmente** cando a simplicidade operativa é prioritaria.
- **Caché como dato derivado**, nunca como fonte de verdade.
- **Se se gaña**: latencia e simplicidade. **Se se paga**: acoplamento ao despregamento único.

### Conceptos a verificar

*Architecture quantum* · capas fronte a *tiers* · monolito modular · *scale-up/scale-out* · acoplamento de datos.

## Preguntas probables e puntos de atención

1. Cantos *quanta* ten o sistema? Por que?
2. Que decisións arquitectónicas son significativas e cales son circunstanciais?
3. Que se gaña e que se paga co estilo elixido?
4. Que alternativas se descartaron e por que?
5. Como se relacionan as características impulsoras coas tácticas?
6. Que lección é transferible a outro sistema?

### Sinais de alarma

- Confundir plataforma ou infraestrutura con estilo arquitectónico.
- Non identificar o acoplamento de datos.
- Describir a solución sen xustificar os *trade-offs*.

<div class="pagebreak"></div>

## Rúbrica (100 puntos)

::: {.rubrica}
| Bloque | Que se valora | Pts | Nota | Observacións |
|---:|---|---:|---|---|
| **A** | Problema, contexto e análise arquitectónico (estilos, topoloxía e datos; evolución) | 35 | | |
| **B** | Características impulsoras, *trade-offs* e riscos (con tácticas e a súa evolución) | 35 | | |
| **C** | Presentación, leccións aprendidas, pregunta guía e axuste ao tempo | 30 | | |
| **Total** |  | **100** | | |
:::

> **Escala**: Excelente 9–10 · Notable 7–8 · Aprobado 5–6 · Insuficiente <5.
> Valórase o **uso correcto do vocabulario** e a **xustificación de cada afirmación**.

## Notas da defensa

::: {.notas}
:::
