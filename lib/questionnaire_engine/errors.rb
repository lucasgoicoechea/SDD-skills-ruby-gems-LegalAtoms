# frozen_string_literal: true

module QuestionnaireEngine
  class Error < StandardError; end

  class ConfigurationLoadError < Error; end

  class ValidationError < Error
    attr_reader :source, :errors

    def initialize(source:, errors:)
      @source = source
      @errors = errors
      super(build_message)
    end

    private

    def build_message
      details = errors.map { |error| "- #{error}" }.join("\n")
      "Configuration validation failed for #{source}:\n#{details}"
    end
  end

  class StaticAnalysisError < Error
    attr_reader :issues

    def initialize(issues:)
      @issues = issues
      super(build_message)
    end

    private

    def build_message
      details = issues.map { |issue| "- #{issue}" }.join("\n")
      "Static analysis failed:\n#{details}"
    end
  end

  class CompilationError < Error; end
end
