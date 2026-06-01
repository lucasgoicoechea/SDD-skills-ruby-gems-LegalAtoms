# frozen_string_literal: true

module QuestionnaireEngine
  module Conditions
    class ValueCheckCondition
      attr_reader :question_path, :expected_value

      def initialize(question_path:, expected_value:)
        @question_path = question_path
        @expected_value = expected_value
      end

      def dependencies
        [question_path]
      end
    end
  end
end
