# html-brief

`html-brief` is an Agent Skill for turning data, experiment records, and conceptual flows into one self-contained interactive HTML report.

It ships as a recipe plus reusable templates. The agent reads only the needed blocks from `templates/blocks/`, adapts the data, and writes one HTML file with inline CSS/JS and pinned CDN dependencies.

## Repository layout

```text
.
├── SKILL.md                 # Agent-facing workflow
├── README.md                # Maintainer overview
├── LICENSE
├── assets/                  # Static assets or generated screenshots
├── docs/                    # Human-facing docs
├── examples/                # Complete generated reports
├── references/              # Design rules and implementation patterns
├── scripts/                 # Validation and utility scripts
└── templates/
    └── blocks/              # Reusable HTML/CSS/JS snippets
```

## Blocks

- `table.html`: List.js search, sort, header filters, and column drag.
- `flowchart.html`: Vue SVG flowchart with draggable nodes and anchored connectors.
- `experiment.html`: metrics, confusion matrix, and run timeline.
- `classification-diagnostics.html`: ROC curve, PR curve, threshold confusion matrix, and per-class metrics from binary predictions.
- `range-slider.html`: standalone dual-thumb range slider.
- `filter-column.html` and `column-drag.html`: focused recipes for composing table behavior.

## Validation

Run:

```bash
./scripts/validate.sh
```

The script checks required files, extracts inline JavaScript from templates/examples, and runs `node --check` when Node is available.

## Notes

Generated reports require network access for Google Fonts and pinned CDN scripts unless the templates are adapted to vendor those assets.
