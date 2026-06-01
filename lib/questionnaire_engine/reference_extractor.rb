# frozen_string_literal: true

module QuestionnaireEngine
  class ReferenceExtractor
    REFERENCE_PATTERN = /\{\{\s*([a-z][a-z0-9_]*(?:\[[0-9]+\])?(?:\.[a-z][a-z0-9_]*(?:\[[0-9]+\])?)*)\s*\}\}/.freeze

    def references_in(text)
      text.to_s.scan(REFERENCE_PATTERN).flatten.uniq
    end
  end
end
