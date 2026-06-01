# frozen_string_literal: true

module QuestionnaireEngine
  module Domain
    class OptionDefinition
      attr_reader :label, :value, :metadata

      def initialize(label:, value:, metadata: {})
        @label = label
        @value = value
        @metadata = metadata.freeze
      end
    end
  end
end
