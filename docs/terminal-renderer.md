# Terminal Renderer

Evaluated questionnaires are rendered as plain text for the assignment command. Rendering is an adapter over `EvaluationResult`; it does not evaluate visibility, resolve references, or mutate responses.

## Rendering flow

```mermaid
flowchart TD
  A[EvaluationResult] --> B[TerminalRenderer]
  B --> C[Questionnaire headings]
  B --> D[Visible question numbering]
  B --> E[Question details]
  B --> F[Visibility annotations]
  B --> G[Repeatable group items]
  C --> H[Plain text output]
  D --> H
  E --> H
  F --> H
  G --> H
```

Diagram source: `docs/diagrams/terminal-rendering-flow.mmd`.

## Output rules

| Area | Rule |
|---|---|
| Questionnaires | Rendered as bold-style Markdown headings, e.g. `**Personal Information**`. |
| Hidden questions | Not printed. |
| Numbering | Restarted per questionnaire and applied to visible top-level questions. |
| Text questions | Current answer is printed when present, followed by configured length constraints. |
| Boolean questions | Rendered as yes/no radio-style options. |
| Radio questions | Rendered with `(x)` for the selected option. |
| Checkbox questions | Rendered with `[x]` for selected options. |
| Dropdown questions | Rendered with `<x>` for the selected option. |
| Visibility | Rendered below the question body with `<Visible>`, `<AND Visible>`, `<OR Visible>`, or `<NOT Visible>`. |
| Repeating groups | Rendered as item sections using runtime response indexes. |

## Adapter boundary

The renderer consumes evaluated objects only:

- `EvaluatedQuestionnaire`
- `EvaluatedQuestion`
- `EvaluationResult`

Raw YAML, schema validation, static analysis, visibility evaluation, and reference resolution remain outside the renderer.

## Command

```bash
ruby questionnaire.rb --config config/personal_information.yaml,config/about_the_situation.yaml --responses config/user_response.yaml
```
