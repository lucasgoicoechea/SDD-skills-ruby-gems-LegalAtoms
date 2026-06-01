# frozen_string_literal: true

require "json"

module QuestionnaireEngine
  class SchemaValidator
    def initialize(schema_path:)
      @schema_path = schema_path
    end

    def validate!(payload, source:)
      errors = schema.validate(payload).map { |error| format_error(error) }
      raise ValidationError.new(source: source, errors: errors) if errors.any?

      true
    end

    private

    attr_reader :schema_path

    def schema
      @schema ||= begin
        require "json_schemer"
        JSONSchemer.schema(JSON.parse(File.read(schema_path)))
      rescue LoadError
        raise ValidationError.new(
          source: schema_path,
          errors: ["json_schemer gem is required for JSON Schema validation"]
        )
      end
    end

    def format_error(error)
      pointer = error["data_pointer"] || error[:data_pointer] || ""
      type = error["type"] || error[:type] || "schema"
      detail = error["details"] || error[:details] || {}
      suffix = detail.empty? ? "" : " #{detail}"
      "#{pointer.empty? ? "/" : pointer}: #{type}#{suffix}"
    end
  end
end
