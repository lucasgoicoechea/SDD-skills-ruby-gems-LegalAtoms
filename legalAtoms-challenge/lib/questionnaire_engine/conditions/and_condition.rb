# frozen_string_literal: true

module QuestionnaireEngine
  module Conditions
    class AndCondition
      attr_reader :conditions

      def initialize(conditions:)
        @conditions = conditions.freeze
      end

      def dependencies
        conditions.flat_map(&:dependencies)
      end
    end
  end
end
