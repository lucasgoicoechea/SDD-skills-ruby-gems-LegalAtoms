# frozen_string_literal: true

module QuestionnaireEngine
  class QuestionnaireCompiler
    def initialize(preset_registry: PresetRegistry.new)
      @preset_registry = preset_registry
    end

    def compile_all(payloads)
      payloads.map { |payload| compile(payload) }
    end

    def compile(payload)
      questionnaire_id = fetch(payload, "id")

      Domain::QuestionnaireDefinition.new(
        id: questionnaire_id,
        title: fetch(payload, "title"),
        questions: compile_questions(fetch(payload, "questions"), parent_path: questionnaire_id)
      )
    end

    private

    attr_reader :preset_registry

    def compile_questions(raw_questions, parent_path:)
      raw_questions.map do |raw_question|
        compile_question(raw_question, parent_path: parent_path)
      end
    end

    def compile_question(raw_question, parent_path:)
      id = fetch(raw_question, "id")
      type = fetch(raw_question, "type")
      path = "#{parent_path}.#{id}"

      Domain::QuestionDefinition.new(
        id: id,
        path: path,
        type: type,
        label: fetch(raw_question, "label"),
        min_length: raw_question["min_length"],
        max_length: raw_question["max_length"],
        options: compile_options(raw_question),
        visibility: compile_condition(raw_question["visibility"]),
        allow_other: raw_question.fetch("allow_other", false),
        allow_none_of_the_above: raw_question.fetch("allow_none_of_the_above", false),
        item_label: raw_question["item_label"],
        min_items: raw_question["min_items"],
        max_items: raw_question["max_items"],
        questions: compile_child_questions(raw_question, path: path)
      )
    end

    def compile_child_questions(raw_question, path:)
      return [] unless raw_question["questions"]

      compile_questions(raw_question["questions"], parent_path: path)
    end

    def compile_options(raw_question)
      options = if raw_question["options_source"]
                  preset_registry.options_for(raw_question["options_source"])
                else
                  Array(raw_question["options"]).map do |option|
                    Domain::OptionDefinition.new(label: fetch(option, "label"), value: fetch(option, "value"))
                  end
                end

      options = options + [Domain::OptionDefinition.new(label: "Other", value: "_", metadata: { kind: "other" })] if raw_question["allow_other"]
      if raw_question["allow_none_of_the_above"]
        options = options + [Domain::OptionDefinition.new(label: "None of the above", value: "none_of_the_above", metadata: { kind: "none_of_the_above" })]
      end

      options.freeze
    end

    def compile_condition(raw_condition)
      return nil unless raw_condition

      case fetch(raw_condition, "type")
      when "value_check"
        Conditions::ValueCheckCondition.new(
          question_path: fetch(raw_condition, "question"),
          expected_value: fetch(raw_condition, "equals")
        )
      when "and"
        Conditions::AndCondition.new(conditions: compile_condition_list(raw_condition))
      when "or"
        Conditions::OrCondition.new(conditions: compile_condition_list(raw_condition))
      when "not"
        Conditions::NotCondition.new(condition: compile_condition(fetch(raw_condition, "condition")))
      else
        raise CompilationError, "Unknown condition type: #{raw_condition['type']}"
      end
    end

    def compile_condition_list(raw_condition)
      fetch(raw_condition, "conditions").map { |condition| compile_condition(condition) }
    end

    def fetch(hash, key)
      hash.fetch(key)
    rescue KeyError
      raise CompilationError, "Missing required key: #{key}"
    end
  end
end

