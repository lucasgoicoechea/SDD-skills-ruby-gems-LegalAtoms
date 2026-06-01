# frozen_string_literal: true

module QuestionnaireEngine
  module Domain
    class QuestionDefinition
      attr_reader :id,
                  :path,
                  :type,
                  :label,
                  :min_length,
                  :max_length,
                  :options,
                  :visibility,
                  :allow_other,
                  :allow_none_of_the_above,
                  :item_label,
                  :min_items,
                  :max_items,
                  :questions

      def initialize(attributes)
        @id = attributes.fetch(:id)
        @path = attributes.fetch(:path)
        @type = attributes.fetch(:type)
        @label = attributes.fetch(:label)
        @min_length = attributes[:min_length]
        @max_length = attributes[:max_length]
        @options = Array(attributes[:options]).freeze
        @visibility = attributes[:visibility]
        @allow_other = attributes.fetch(:allow_other, false)
        @allow_none_of_the_above = attributes.fetch(:allow_none_of_the_above, false)
        @item_label = attributes[:item_label]
        @min_items = attributes[:min_items]
        @max_items = attributes[:max_items]
        @questions = Array(attributes[:questions]).freeze
      end

      def visible_by_default?
        visibility.nil?
      end

      def repeating_group?
        type == "repeating_group"
      end

      def leaf?
        questions.empty?
      end
    end
  end
end
