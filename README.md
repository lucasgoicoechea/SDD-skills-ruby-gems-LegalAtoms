# Questionnaire Evaluation Engine

Configurable questionnaire evaluation engine for the LegalAtoms coding assignment. YAML questionnaire definitions are intended to be validated, compiled into an internal representation, checked through static analysis, evaluated against user responses, and rendered through a terminal adapter.

## Current status

Final verification is complete. The runtime, tests, documentation, and assignment command are ready for packaging review.

## Target command

```bash
ruby questionnaire.rb --config personal_information.yaml,about_the_situation.yaml --responses user_response.yaml
```

## Architecture summary

```mermaid
flowchart TD
  A[YAML questionnaire files] --> B[JSON Schema validation]
  B --> C[Configuration compiler]
  C --> D[Intermediate representation]
  D --> E[Static analyzer]
  E --> F[Evaluation engine]
  F --> G[Terminal renderer]
```

Core idea: questionnaire configuration is treated as a declarative domain contract, not as a terminal rendering template.

| Layer | Responsibility |
|---|---|
| YAML configuration | Declares questionnaires, questions, options, visibility, references, and repeatable groups. |
| JSON Schema validation | Rejects malformed configuration before domain loading. |
| Compiler | Normalizes raw YAML into typed internal definitions. |
| Static analyzer | Detects broken references, invalid conditions, type mismatches, and dependency cycles. |
| Evaluation engine | Resolves visibility, references, response state, and active/inactive answers. |
| Terminal renderer | Prints evaluated questionnaires without owning business rules. |

## Assignment coverage plan

| Requirement | Contract implementation |
|---|---|
| Questionnaire title and questions | `config/personal_information.yaml` and `config/about_the_situation.yaml`. |
| Text question | `min_length` and `max_length` configuration. |
| Checkbox question | `options_source: ethnicities`, `allow_other`, and `allow_none_of_the_above`. |
| Radio question | Inline options and `options_source: genders`. |
| Dropdown question | `options_source: us_states_sample` and `options_source: countries_sample`. |
| Boolean question | Boolean question type with true/false rendering planned. |
| Visibility conditions | `value_check`, `and`, `or`, and `not` condition tree in JSON Schema. |
| Question references | `{{ questionnaire.question }}` interpolation syntax. |
| Repeating groups | `repeating_group` compound question type with repeated child questions. |
| Stale answers | Sample response preserves `country` while the country question is hidden. |
| JSON Schema validation | `schema/questionnaire.schema.json`. |
| Static analysis | Reference checks, condition target checks, value compatibility, and cycle detection. |
| Evaluation engine | Visibility, resolved labels, active answers, inactive answers, and repeatable answer paths. |
| Terminal renderer | Assignment-compatible plain text output from `EvaluationResult`. |
| RSpec tests | Unit coverage for parser, analyzer, evaluator, and renderer. |

## Project structure

```text
questionnaire.rb                 # CLI entrypoint for validation and compilation
lib/                             # Domain, compiler, analyzer, evaluator, renderer
config/                          # Example questionnaire and response YAML files
schema/                          # JSON Schema for questionnaire configuration
spec/                            # RSpec test suite
skills/                          # Vendored workflow skills and selection notes
docs/
  architecture.md                # Architecture notes and review guide
  configuration.md               # YAML contract and response shape
  intermediate-representation.md # Compiled domain model notes
  static-analysis.md             # Static analyzer checks and error model
  evaluation.md                  # Evaluation engine behavior
  terminal-renderer.md           # Plain text renderer behavior
  final-verification.md         # Requirement coverage and package guidance
  IMPLEMENTATION_JOURNAL.md      # Step-by-step implementation record
  diagrams/
    evaluation-pipeline.mmd      # Pipeline diagram
    dependency-graph.mmd         # Dependency graph diagram
DECISIONS.md                     # Accepted technical decisions
README.md                        # Delivery overview
```

## Documentation standard

All delivery documentation is written in English. First-person and human third-person phrasing are avoided. Passive voice, subjectless statements, and decision records are preferred.

Preferred style:

```md
Decision:
Hidden answers are preserved as inactive values.

Rationale:
Automatic deletion may cause accidental data loss in legal workflows.
```

Avoided style:

```md
Personal attribution or author-focused phrasing.
```

## Development phases

| Phase | Outcome |
|---|---|
| 0. Documentation foundation | README, decisions, architecture notes, diagrams, and implementation journal. |
| 1. Declarative contract | YAML examples and JSON Schema. |
| 2. Compiler and IR | Typed internal representation from validated YAML. |
| 3. Static analyzer | Broken references, invalid conditions, type mismatches, and cycles detected early. |
| 4. Evaluation engine | Visibility, references, active answers, inactive answers, and repeatable groups evaluated. |
| 5. Terminal renderer | Assignment output rendered from `EvaluationResult`. |
| 6. Verification and polish | RSpec coverage, README commands, and final delivery review. |


## Local setup

Ruby 3.x with DevKit is required.

On Windows, RubyInstaller with DevKit is suitable. After installation, ensure Ruby is available in `PATH` or prepend the Ruby bin directory for the current shell.

```powershell
$env:Path = 'C:\Ruby33-x64\bin;' + $env:Path
$env:BUNDLE_USER_HOME = Join-Path (Get-Location) '.bundle'
$env:BUNDLE_PATH = Join-Path (Get-Location) 'vendor\bundle'
$env:GEM_HOME = Join-Path (Get-Location) 'vendor\bundle\ruby\3.3.0'
$env:GEM_PATH = $env:GEM_HOME
bundle install
```

Installed gems are kept inside `vendor/bundle` and are not intended to be committed.
## Verification target

```bash
bundle exec rspec
ruby questionnaire.rb --config personal_information.yaml,about_the_situation.yaml --responses user_response.yaml
```

## Review path

1. Read `DECISIONS.md` for architecture tradeoffs.
2. Read `docs/architecture.md` for the evaluation model.
3. Read `docs/configuration.md` for the YAML contract.
4. Read `docs/intermediate-representation.md` for compiled model boundaries.
5. Read `docs/static-analysis.md` for analyzer checks.
6. Read `docs/evaluation.md` for response evaluation behavior.
7. Read `docs/terminal-renderer.md` for output rules.
8. Run the RSpec suite.
9. Run the target command and compare terminal output with assignment expectations.

## Next step

Use `legalAtoms-challenge.zip` as the delivery package when packaging has been generated from the workspace.



