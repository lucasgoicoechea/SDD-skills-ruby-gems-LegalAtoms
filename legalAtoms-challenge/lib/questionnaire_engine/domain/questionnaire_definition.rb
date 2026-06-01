# frozen_string_literal: true

module QuestionnaireEngine
  module Domain
    class QuestionnaireDefinition
      attr_reader :id, :title, :questions

      def initialize(id:, title:, questions:)
        @id = id
        @title = title
        @questions = questions.freeze
      end

      def all_questions
        questions.flat_map { |question| flatten_question(question) }
      end

      def question_paths
        all_questions.map(&:path)
      end

      private

      def flatten_question(question)
        [question] + question.questions.flat_map { |child| flatten_question(child) }
      end
    end
  end
end
