# Static Analysis

Compiled questionnaire definitions are analyzed before response evaluation. Static analysis rejects authoring defects that can be detected without user responses.

## Analyzer inputs

| Input | Source |
|---|---|
| Compiled questionnaires | `QuestionnaireCompiler` output. |
| Question path index | All compiled question paths. |
| Label references | Extracted from `{{ path }}` expressions. |
| Visibility dependencies | Extracted from condition objects. |
| Question types and options | Used for value compatibility checks. |

## Checks

| Code | Meaning |
|---|---|
| `unknown_label_reference` | A label reference points to a missing question path. |
| `unknown_condition_target` | A visibility condition points to a missing question path. |
| `incompatible_condition_value` | A visibility comparison value does not match the target question type. |
| `dependency_cycle` | References or visibility dependencies create a cycle. |

## Flow

```mermaid
flowchart TD
  A[Compiled questionnaire definitions] --> B[Build question path index]
  A --> C[Extract label references]
  A --> D[Extract visibility dependencies]
  B --> E[Unknown path checks]
  C --> E
  D --> E
  E --> F[Type compatibility checks]
  F --> G[Dependency graph]
  G --> H[Cycle detection]
  H --> Result{Errors found?}`r`n  Result -- Yes --> J[Return static analysis errors]`r`n  Result -- No --> K[Allow evaluation phase]
```

Diagram source: `docs/diagrams/static-analysis-flow.mmd`.

## Type compatibility

| Target type | Accepted `equals` value |
|---|---|
| `text` | String value. |
| `boolean` | Boolean value. |
| `radio` | One of the compiled option values. |
| `dropdown` | One of the compiled option values. |
| `checkbox` | One of the compiled option values. |
| `repeating_group` | Not accepted as a direct value-check target. |

## Path normalization

Runtime indexed paths are normalized for static checks.

```text
personal_information.children[0].name
```

is checked against the compiled structural path:

```text
personal_information.children.name
```

## CLI behavior

The CLI now validates schema, compiles YAML, and runs static analysis before later evaluation phases.

```bash
ruby questionnaire.rb --config config/personal_information.yaml,config/about_the_situation.yaml --responses config/user_response.yaml
```

Final terminal rendering remains intentionally deferred to the evaluation and renderer phases.

