# frozen_string_literal: true

module QuestionnaireEngine
  class ReferenceResolver
    PLACEHOLDER = "[missing: %<path>s]"

    def initialize(response_store:, visibility_by_path:, reference_extractor: ReferenceExtractor.new)
      @response_store = response_store
      @visibility_by_path = visibility_by_path
      @reference_extractor = reference_extractor
    end

    def resolve(text)
      text.to_s.gsub(ReferenceExtractor::REFERENCE_PATTERN) do
        path = Regexp.last_match(1)
        value_for(path)
      end
    end

    private

    attr_reader :response_store, :visibility_by_path, :reference_extractor

    def value_for(path)
      normalized_path = normalize_path(path)
      value = response_store.answer_for(path)

      return placeholder(path) unless visibility_by_path[normalized_path]
      return placeholder(path) if value.nil?

      format_value(value)
    end

    def placeholder(path)
      format(PLACEHOLDER, path: path)
    end

    def format_value(value)
      case value
      when Hash
        selected = value["selected"] || value[:selected]
        return Array(selected).join(", ") if selected

        value.to_s
      when Array
        value.join(", ")
      else
        value.to_s
      end
    end

    def normalize_path(path)
      path.to_s.gsub(/\[[0-9]+\]/, "")
    end
  end
end
