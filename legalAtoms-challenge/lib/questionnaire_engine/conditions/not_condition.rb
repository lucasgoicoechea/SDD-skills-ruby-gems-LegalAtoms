# frozen_string_literal: true

module QuestionnaireEngine
  module Conditions
    class NotCondition
      attr_reader :condition

      def initialize(condition:)
        @condition = condition
      end

      def dependencies
        condition.dependencies
      end
    end
  end
end
