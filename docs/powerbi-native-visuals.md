# Power BI native visuals: the only visuals this project may use

Two guardrails apply at every step (wireframe intake, mockup, design spec, report pages, review):

1. **Power BI-feasible only.** Every visual in the mockup and the spec must be buildable with a built-in
   Power BI visual and its standard formatting options. If the mockup can show something, Power BI must be able to show it too.
2. **No custom visuals.** No AppSource or organizational visuals, no `.pbiviz` files, no
   `publicCustomVisuals` entries in `report.json`, and no `CustomVisual` resource packages. No R or Python
   script visuals either.

The source of truth for visual type ids and roles is `powerbi-report-author catalog describe <type>`. If an id
below is not in the catalog, use the catalog's id for the same built-in visual and note it in the build notes.

## Allowed (built-in, PBIR `visualType`)
| Need | visualType |
|------|-----------|
| KPI card (value, reference label, delta, goal) | `cardVisual` (new card; never the legacy `card`) |
| Several values in one tile | `multiRowCard` |
| Value vs target with trend | `kpi` |
| Value vs target on a dial | `gauge` |
| Trend | `lineChart`, `areaChart`, `stackedAreaChart` |
| Columns / bars | `clusteredColumnChart`, `clusteredBarChart`, `columnChart` (stacked), `barChart` (stacked), `hundredPercentStackedColumnChart`, `hundredPercentStackedBarChart` |
| Columns plus line on a second axis | `lineClusteredColumnComboChart`, `lineStackedColumnComboChart` |
| Rank change over time | `ribbonChart` |
| Bridge / contribution | `waterfallChart` |
| Stages | `funnel` |
| Correlation | `scatterChart` |
| Part of whole | `donutChart`, `pieChart`, `treemap` |
| Table / matrix (with conditional formatting, sparklines, expand/collapse) | `tableEx`, `pivotTable` |
| Slicers and toggles | `slicer`, `advancedSlicerVisual` (button slicer) |
| Text, header, banner | `textbox`, or `cardVisual` bound to a DAX text measure for dynamic text |
| Images, shapes, navigation | `image`, `shape`, `actionButton` |
| Map with points | `azureMap` |
| Drill / drivers (only if asked) | `decompositionTreeVisual`, `keyDriversVisual` |

## Not allowed
| Not allowed | Why | Use instead |
|-------------|-----|-------------|
| Any AppSource / organizational / `.pbiviz` custom visual | Guardrail 2 | The closest built-in visual above |
| `scriptVisual` (R), `pythonVisual` | Needs a runtime, does not render in DirectQuery-only setups, and counts as custom | A built-in chart |
| `qnaVisual` (Q&A), `map` (Bing), `filledMap` | Being deprecated | `azureMap`, or a bar chart by region |
| `shapeMap` | Preview feature | A bar chart or `azureMap` |
| Legacy `card` | Fails PBIR validation | `cardVisual` |

## Patterns that are feasible natively (use these, do not invent others)
- **Delta pill on a card** (e.g. "↓ -19.3%"): a `cardVisual` reference label bound to a DAX measure, coloured
  by conditional formatting (red when negative, green when positive). The arrow is part of the measure's
  format string or text.
- **"Goal: x" under a value:** a second reference label on the same `cardVisual`.
- **Dimension toggle (e.g. Tier / Specialty):** a field parameter (DAX table) shown in a single-select
  `slicer` or `advancedSlicerVisual` styled as buttons.
- **Green/red cells versus goal:** conditional formatting (rules or a field value measure) on `tableEx` / `pivotTable`.
- **Expandable region rows:** a `pivotTable` with a row hierarchy (+/- icons on).
- **Dynamic insight sentence:** a DAX measure that returns text, shown in a `cardVisual` or as a dynamic value in a `textbox`.
- **Cumulative line:** a DAX running-total measure on a `lineChart`.
- **Combo with two axes:** `lineClusteredColumnComboChart`.

## Not feasible natively (flag, never fake)
Animations, hover effects beyond the standard tooltip and report-page tooltips, gradients or shadows that the
format pane cannot set, free-form SVG drawings, charts inside table cells other than built-in sparklines, sankey
or chord charts, bullet charts, radial bars, word clouds, and calendar heatmaps that need a custom visual. Mark the
visual `Not supported` with the closest built-in alternative, and get the analyst's approval for it.
