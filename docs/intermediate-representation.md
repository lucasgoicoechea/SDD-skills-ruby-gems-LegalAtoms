# Intermediate Representation

Validated YAML is compiled into a small set of domain definitions. The compiled model is intended to be stable, mostly immutable, and independent from terminal rendering.

## Compilation boundary

```mermaid
flowchart LR
  A[Validated YAML hashes] --> B[QuestionnaireCompiler]
  B --> C[QuestionnaireDefinition]
  C --> D[QuestionDefinition]
  D --> E[OptionDefinition]
  D --> F[Condition objects]
  F --> G[Dependency extraction]
```

Diagram source: `docs/diagrams/intermediate-representation.mmd`.

## Domain objects

| Object | Purpose |
|---|---|
| `QuestionnaireDefinition` | Holds questionnaire id, title, and compiled top-level questions. |
| `QuestionDefinition` | Holds normalized question data, options, visibility, and child questions. |
| `OptionDefinition` | Holds normalized option label, value, and metadata. |
| `ValueCheckCondition` | Holds a target question path and expected value. |
| `AndCondition` | Holds all child conditions that must evaluate to true. |
| `OrCondition` | Holds child conditions where at least one must evaluate to true. |
| `NotCondition` | Holds a child condition that must evaluate to false. |

## Normalization rules

| Input shape | Compiled shape |
|---|---|
| Inline `options` | `OptionDefinition` collection. |
| `options_source` | Preset-expanded `OptionDefinition` collection. |
| `allow_other: true` | Extra option with value `_` and metadata kind `other`. |
| `allow_none_of_the_above: true` | Extra option with value `none_of_the_above` and metadata kind `none_of_the_above`. |
| Nested repeating group questions | Child `QuestionDefinition` collection under the parent repeating group. |
| Visibility YAML | Condition object tree. |

## Question paths

Top-level questions use questionnaire-prefixed paths.

```text
personal_information.name
about_the_situation.state
```

Repeating group child definitions use structural paths before runtime indexes exist.

```text
personal_information.children.name
personal_information.children.school
```

Runtime evaluation may later resolve indexed answer paths.

```text
personal_information.children[0].name
personal_information.children[1].school
```

## Immutability rule

Compiled collections are frozen after construction. Evaluation state is expected to be produced by evaluator objects instead of mutating compiled definitions.

## Current CLI behavior

The current CLI validates and compiles questionnaire configuration, then prints a compilation summary.

```bash
ruby questionnaire.rb --config config/personal_information.yaml,config/about_the_situation.yaml --responses config/user_response.yaml
```

Terminal rendering is intentionally deferred to the evaluation and renderer phases.


