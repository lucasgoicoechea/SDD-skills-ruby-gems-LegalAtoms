# frozen_string_literal: true

module QuestionnaireEngine
  class QuestionnaireEvaluator
    def evaluate(questionnaires:, responses:)
      response_store = ResponseStore.new(responses)
      question_index = build_question_index(questionnaires)
      visibility_by_path = build_visibility_map(questionnaires, response_store)
      partitioned_answers = partitioned_answers(response_store, question_index, visibility_by_path)
      reference_resolver = ReferenceResolver.new(
        response_store: response_store,
        visibility_by_path: visibility_by_path
      )

      Evaluation::EvaluationResult.new(
        questionnaires: evaluate_questionnaires(questionnaires, response_store, visibility_by_path, reference_resolver),
        active_answers: partitioned_answers.fetch(:active),
        inactive_answers: partitioned_answers.fetch(:inactive)
      )
    end

    private

    def build_question_index(questionnaires)
      questionnaires.flat_map(&:all_questions).each_with_object({}) do |question, index|
        index[question.path] = question
      end
    end

    def build_visibility_map(questionnaires, response_store)
      evaluator = VisibilityEvaluator.new(response_store: response_store)
      visibility_by_path = {}

      questionnaires.each do |questionnaire|
        questionnaire.questions.each do |question|
          collect_visibility(question, evaluator, visibility_by_path, parent_visible: true)
        end
      end

      visibility_by_path
    end

    def collect_visibility(question, evaluator, visibility_by_path, parent_visible:)
      visible = parent_visible && evaluator.visible?(question)
      visibility_by_path[question.path] = visible

      question.questions.each do |child|
        collect_visibility(child, evaluator, visibility_by_path, parent_visible: visible)
      end
    end

    def evaluate_questionnaires(questionnaires, response_store, visibility_by_path, reference_resolver)
      questionnaires.map do |questionnaire|
        Evaluation::EvaluatedQuestionnaire.new(
          definition: questionnaire,
          questions: questionnaire.questions.map do |question|
            evaluate_question(question, response_store, visibility_by_path, reference_resolver)
          end
        )
      end
    end

    def evaluate_question(question, response_store, visibility_by_path, reference_resolver)
      Evaluation::EvaluatedQuestion.new(
        definition: question,
        visible: visibility_by_path.fetch(question.path, false),
        resolved_label: reference_resolver.resolve(question.label),
        answer: response_store.answer_for(question.path),
        children: question.questions.map do |child|
          evaluate_question(child, response_store, visibility_by_path, reference_resolver)
        end
      )
    end

    def partitioned_answers(response_store, question_index, visibility_by_path)
      response_store.flattened_answers(question_index: question_index).each_with_object(
        { active: {}, inactive: {} }
      ) do |(path, value), buckets|
        normalized_path = normalize_path(path)
        bucket = visibility_by_path[normalized_path] ? :active : :inactive
        buckets[bucket][path] = value
      end
    end

    def normalize_path(path)
      path.to_s.gsub(/\[[0-9]+\]/, "")
    end
  end
end
