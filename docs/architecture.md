# Architecture Notes

The questionnaire evaluation engine is structured as a small domain pipeline. Configuration is validated and transformed before any terminal output is produced.

## Pipeline

```mermaid
flowchart TD
  A[YAML questionnaire files] --> B[JSON Schema validation]
  B --> C[Configuration compiler]
  C --> D[Intermediate representation]
  D --> E[Static analyzer]
  E --> F[Evaluation engine]
  F --> G[Evaluation result]
  G --> H[Terminal renderer]
```

Diagram source: `docs/diagrams/evaluation-pipeline.mmd`.

## Main components

| Component | Responsibility |
|---|---|
| `QuestionnaireLoader` | Reads YAML files and returns raw configuration documents. |
| `SchemaValidator` | Applies JSON Schema validation before domain compilation. |
| `QuestionnaireCompiler` | Converts raw hashes into internal definitions. |
| `PresetRegistry` | Expands supported `options_source` values into concrete options. |
| `QuestionnaireDefinition` | Represents a compiled questionnaire contract. |
| `QuestionDefinition` | Represents a compiled question, including child questions for repeatable groups. |
| `OptionDefinition` | Represents normalized option labels, values, and metadata. |
| `StaticAnalyzer` | Finds invalid references, invalid conditions, type mismatches, and cycles. |
| `ResponseStore` | Provides raw stored answers by stable question path. |
| `VisibilityEvaluator` | Evaluates condition trees against current responses. |
| `ReferenceResolver` | Interpolates question labels using visible active answers. |
| `QuestionnaireEvaluator` | Produces `EvaluationResult` with visible questions and active/inactive answers. |
| `EvaluationResult` | Holds evaluated questionnaires, visible questions, active answers, and inactive answers. |
| `TerminalRenderer` | Prints evaluated questionnaires in assignment format. |

## Configuration contract

Configuration details are documented in `docs/configuration.md`.

Contract highlights:

- Stable paths use `<questionnaire_id>.<question_id>`.
- Label references use `{{ questionnaire.question }}`.
- Visibility rules use a recursive condition tree.
- Presets are declared with `options_source`.
- Repeating groups are modeled as compound questions.
- Stale answers are preserved as inactive evaluated values.

## Intermediate representation

Compiled model details are documented in `docs/intermediate-representation.md`.

Current compiled objects:

- `QuestionnaireEngine::Domain::QuestionnaireDefinition`
- `QuestionnaireEngine::Domain::QuestionDefinition`
- `QuestionnaireEngine::Domain::OptionDefinition`
- `QuestionnaireEngine::Conditions::ValueCheckCondition`
- `QuestionnaireEngine::Conditions::AndCondition`
- `QuestionnaireEngine::Conditions::OrCondition`
- `QuestionnaireEngine::Conditions::NotCondition`

## Static analyzer

Static analyzer details are documented in `docs/static-analysis.md`.

Current checks:

- Unknown label references.
- Unknown visibility condition targets.
- Incompatible `value_check` values.
- Dependency cycles across references and visibility rules.

## Evaluation engine

Evaluation details are documented in `docs/evaluation.md`.

Current behavior:

- Visibility conditions are evaluated against `ResponseStore`.
- Labels are resolved through visibility-aware references.
- Stored answers are partitioned into active and inactive answer maps.
- Repeatable group answers are flattened with runtime indexes.

## Terminal renderer

Renderer details are documented in `docs/terminal-renderer.md`.

Current behavior:

- Hidden questions are omitted.
- Visible top-level questions are numbered per questionnaire.
- Text answers, constraints, options, visibility annotations, and repeatable group items are printed.
- Rendering consumes only `EvaluationResult`.

## Dependency graph

Visibility conditions and label references create dependencies between questions.

```mermaid
flowchart LR
  A[personal_information.name] -- label reference --> B[personal_information.date_of_birth]
  C[personal_information.has_alias] -- visibility --> D[personal_information.alias]
  E[about_the_situation.lives_in_us] -- visibility --> F[about_the_situation.state]
  G[about_the_situation.situation] -- visibility --> F
```

Diagram source: `docs/diagrams/dependency-graph.mmd`.

## Evaluation model

Evaluation produces a derived state instead of mutating stored responses.

```text
Raw responses
  -> visibility evaluation
  -> active answer set
  -> inactive answer set
  -> resolved labels
  -> visible question list
  -> terminal output
```

Stored answers remain intact. Evaluated answers determine what can be rendered or exported.

## Reference behavior

Question labels may contain references such as:

```text
What is {{ personal_information.name }}'s date of birth?
```

Resolution rules:

| Referenced answer state | Render behavior |
|---|---|
| Visible and answered | Render stored value. |
| Visible and unanswered | Render `[missing: path]`. |
| Hidden by visibility | Render `[missing: path]`. |
| Unknown path | Static analysis error. |

## Static analysis scope

Static analysis is intended to catch authoring mistakes before runtime evaluation.

Minimum checks:

- Unknown question ids in visibility conditions.
- Unknown question ids in label references.
- Invalid condition value types.
- Cycles between visibility dependencies.
- Cycles between label references.
- Invalid preset names.

## Renderer boundary

Terminal rendering receives an evaluated model only. Raw YAML and raw response mutation remain outside the renderer boundary.

This boundary allows terminal output to be replaced or extended without changing visibility, reference, or stale-answer behavior.


