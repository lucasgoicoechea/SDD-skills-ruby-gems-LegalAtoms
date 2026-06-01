# Evaluation Engine

Compiled and statically analyzed questionnaires are evaluated against user responses before terminal rendering. Evaluation produces visible questions, resolved labels, active answers, and inactive answers.

## Components

| Component | Responsibility |
|---|---|
| `ResponseStore` | Reads raw answers by stable path and flattens response payloads. |
| `VisibilityEvaluator` | Evaluates condition trees against current responses. |
| `ReferenceResolver` | Replaces `{{ path }}` label references with visible answered values or placeholders. |
| `QuestionnaireEvaluator` | Coordinates visibility, reference resolution, and active/inactive answer partitioning. |
| `EvaluationResult` | Exposes evaluated questionnaires, visible questions, active answers, and inactive answers. |

## Evaluation flow

```mermaid
flowchart TD
  A[Compiled questionnaire definitions] --> B[ResponseStore]
  A --> C[VisibilityEvaluator]
  B --> C
  C --> D[Visibility map]
  D --> E[ReferenceResolver]
  B --> E
  E --> F[Evaluated questions]
  B --> G[Flattened answers]
  D --> H[Active and inactive answer partition]
  G --> H
  F --> Result[EvaluationResult]`r`n  H --> Result
```

Diagram source: `docs/diagrams/evaluation-flow.mmd`.

## Visibility behavior

| Condition state | Result |
|---|---|
| No visibility condition | Visible. |
| `value_check` matches | Visible for that condition. |
| `value_check` does not match | Hidden for that condition. |
| `and` condition | Visible only when every child condition is visible. |
| `or` condition | Visible when at least one child condition is visible. |
| `not` condition | Visible when the child condition is hidden. |
| Missing dependency answer | Hidden for that condition. |
| Parent question hidden | Child questions hidden. |

## Reference behavior

References are resolved after visibility has been evaluated.

| Reference state | Rendered label value |
|---|---|
| Referenced question visible and answered | Answer value. |
| Referenced question visible but unanswered | `[missing: path]`. |
| Referenced question hidden | `[missing: path]`. |

## Active and inactive answers

Stored responses are not mutated. Evaluation partitions flattened answers.

```yaml
active:
  about_the_situation.state: wa
inactive:
  about_the_situation.country: ca
```

The inactive answer remains stored but is excluded from rendered output and future export phases while hidden.

## Repeatable groups

Repeatable group child answers are flattened with runtime indexes.

```text
personal_information.children[0].name
personal_information.children[1].school
```

Static analysis uses structural paths. Evaluation uses indexed answer paths.

