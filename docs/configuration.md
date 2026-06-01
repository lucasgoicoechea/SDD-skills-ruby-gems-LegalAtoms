# Configuration Contract

Questionnaire files are declarative contracts. They describe question structure, visibility rules, references, presets, and repeatable groups. Rendering behavior is derived later by the evaluation engine.

## Files

| File | Purpose |
|---|---|
| `config/personal_information.yaml` | Personal information questionnaire definition. |
| `config/about_the_situation.yaml` | Situation questionnaire definition with cross-question visibility. |
| `config/user_response.yaml` | Sample response payload used by the target CLI command. |
| `schema/questionnaire.schema.json` | JSON Schema for questionnaire configuration files. |

## Stable paths

Question paths use questionnaire id plus question id.

```text
personal_information.name
about_the_situation.lives_in_us
```

Repeatable group runtime paths use indexes.

```text
personal_information.children[0].name
personal_information.children[1].school
```

Stable paths are used by visibility conditions, references, static analysis, and evaluated response lookup.

## Label references

Labels may reference another answer through double curly braces.

```yaml
label: "What is {{ personal_information.name }}'s date of birth?"
```

Resolution behavior:

| State | Output |
|---|---|
| Visible and answered | Stored answer value. |
| Visible and unanswered | `[missing: path]`. |
| Hidden by visibility | `[missing: path]`. |
| Unknown path | Static analysis error. |

## Visibility conditions

Visibility is configured as a condition tree.

```yaml
visibility:
  type: and
  conditions:
    - type: value_check
      question: about_the_situation.lives_in_us
      equals: true
    - type: value_check
      question: about_the_situation.situation
      equals: dv
```

Supported condition types:

| Type | Meaning |
|---|---|
| `value_check` | Checks whether a referenced answer equals a configured value. |
| `and` | Requires all child conditions to be true. |
| `or` | Requires at least one child condition to be true. |
| `not` | Negates a child condition. |

Complex visibility can compose these conditions.

```yaml
visibility:
  type: or
  conditions:
    - type: value_check
      question: about_the_situation.situation
      equals: dv
    - type: not
      condition:
        type: value_check
        question: about_the_situation.lives_in_us
        equals: false
```

## Options and presets

Options may be declared inline.

```yaml
options:
  - label: Domestic Violence
    value: dv
  - label: Sexual Assault
    value: sa
```

Preset options use `options_source`.

```yaml
options_source: genders
options_source: ethnicities
options_source: us_states_sample
options_source: countries_sample
```

Preset expansion is handled by the compiler, not by the renderer.

## Checkbox response shape

Checkbox answers with an `Other` option use a structured response.

```yaml
ethnicities:
  selected:
    - asian
    - _
  other_text: Pacific Islander
```

The selected values remain machine-readable while the free-text value remains attached to the same answer.

## Repeating group shape

Repeating groups are configured as compound questions.

```yaml
- id: children
  type: repeating_group
  label: List each child.
  item_label: Child
  questions:
    - id: name
      type: text
      label: Child name
    - id: date_of_birth
      type: text
      label: Child date of birth
    - id: school
      type: text
      label: Child school
```

Responses are arrays of objects.

```yaml
children:
  - name: Alex
    date_of_birth: "2015-04-20"
    school: Lincoln Elementary
```

## Stale answer example

`config/user_response.yaml` intentionally includes `about_the_situation.country` while `about_the_situation.lives_in_us` is `true`.

Expected evaluation:

```yaml
active:
  about_the_situation.lives_in_us: true
  about_the_situation.state: wa
inactive:
  about_the_situation.country: ca
```

The stored answer is preserved. The evaluated output excludes it while the country question is hidden.

