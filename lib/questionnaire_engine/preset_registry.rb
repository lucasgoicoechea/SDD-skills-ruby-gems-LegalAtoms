# frozen_string_literal: true

module QuestionnaireEngine
  class PresetRegistry
    PRESETS = {
      "genders" => [
        ["Male", "male"],
        ["Female", "female"],
        ["X", "x"]
      ],
      "ethnicities" => [
        ["White", "white"],
        ["Black", "black"],
        ["Asian", "asian"],
        ["Hispanic", "hispanic"]
      ],
      "us_states_sample" => [
        ["California", "ca"],
        ["Florida", "fl"],
        ["New York", "ny"],
        ["Texas", "tx"],
        ["Washington", "wa"]
      ],
      "countries_sample" => [
        ["Canada", "ca"],
        ["Mexico", "mx"],
        ["United Kingdom", "gb"]
      ]
    }.freeze

    def options_for(source)
      entries = PRESETS.fetch(source) do
        raise CompilationError, "Unknown options_source: #{source}"
      end

      entries.map do |label, value|
        Domain::OptionDefinition.new(label: label, value: value)
      end
    end
  end
end
