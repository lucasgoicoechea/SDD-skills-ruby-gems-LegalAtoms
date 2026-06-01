# frozen_string_literal: true

module QuestionnaireEngine
  module Evaluation
    class EvaluatedQuestion
      attr_reader :definition, :visible, :resolved_label, :answer, :children

      def initialize(definition:, visible:, resolved_label:, answer:, children: [])
        @definition = definition
        @visible = visible
        @resolved_label = resolved_label
        @answer = answer
        @children = children.freeze
      end

      def path
        definition.path
      end

      def type
        definition.type
      end

      def visible?
        visible
      end
    end

    class EvaluatedQuestionnaire
      attr_reader :definition, :questions

      def initialize(definition:, questions:)
        @definition = definition
        @questions = questions.freeze
      end

      def id
        definition.id
      end

      def title
        definition.title
      end
    end

    class EvaluationResult
      attr_reader :questionnaires, :active_answers, :inactive_answers

      def initialize(questionnaires:, active_answers:, inactive_answers:)
        @questionnaires = questionnaires.freeze
        @active_answers = active_answers.freeze
        @inactive_answers = inactive_answers.freeze
      end

      def visible_questions
        questionnaires.flat_map { |questionnaire| visible_from(questionnaire.questions) }
      end

      private

      def visible_from(questions)
        questions.flat_map do |question|
          current = question.visible? ? [question] : []
          current + visible_from(question.children)
        end
      end
    end
  end
end
