# frozen_string_literal: true

module QuestionnaireEngine
  class ResponseStore
    attr_reader :responses

    def initialize(responses)
      @responses = responses || {}
    end

    def answer_for(path)
      read_path(path)
    end

    def answered?(path)
      !answer_for(path).nil?
    end

    def flattened_answers(question_index: {})
      flatten_hash(responses, nil, question_index)
    end

    private

    def read_path(path)
      path.to_s.split(".").reduce(responses) do |current, segment|
        return nil if current.nil?

        key, index = parse_segment(segment)
        value = current.is_a?(Hash) ? current[key] : nil
        index.nil? ? value : Array(value)[index]
      end
    end

    def flatten_hash(value, path, question_index)
      structural_path = normalize_path(path)
      question = question_index[structural_path]

      return { path => value } if terminal_answer?(question, value)

      case value
      when Hash
        value.flat_map do |key, child_value|
          child_path = path ? "#{path}.#{key}" : key.to_s
          flatten_hash(child_value, child_path, question_index).to_a
        end.to_h
      when Array
        value.each_with_index.flat_map do |child_value, index|
          child_path = "#{path}[#{index}]"
          flatten_hash(child_value, child_path, question_index).to_a
        end.to_h
      else
        path ? { path => value } : {}
      end
    end

    def terminal_answer?(question, value)
      return false unless question
      return false if question.repeating_group?
      return true unless value.is_a?(Hash)

      question.type == "checkbox"
    end

    def parse_segment(segment)
      match = segment.match(/\A([^\[]+)(?:\[(\d+)\])?\z/)
      [match[1], match[2]&.to_i]
    end

    def normalize_path(path)
      path.to_s.gsub(/\[[0-9]+\]/, "")
    end
  end
end
