# frozen_string_literal: true

module QuestionnaireEngine
  class VisibilityEvaluator
    def initialize(response_store:)
      @response_store = response_store
    end

    def visible?(question)
      return true unless question.visibility

      evaluate(question.visibility)
    end

    private

    attr_reader :response_store

    def evaluate(condition)
      case condition
      when Conditions::ValueCheckCondition
        matches_expected_value?(response_store.answer_for(condition.question_path), condition.expected_value)
      when Conditions::AndCondition
        condition.conditions.all? { |child| evaluate(child) }
      when Conditions::OrCondition
        condition.conditions.any? { |child| evaluate(child) }
      when Conditions::NotCondition
        !evaluate(condition.condition)
      else
        true
      end
    end

    def matches_expected_value?(actual, expected)
      case actual
      when Hash
        selected_values = Array(actual["selected"] || actual[:selected])
        selected_values.include?(expected)
      when Array
        actual.include?(expected)
      else
        actual == expected
      end
    end
  end
end
