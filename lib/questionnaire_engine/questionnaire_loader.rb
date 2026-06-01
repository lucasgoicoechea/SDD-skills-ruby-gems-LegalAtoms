# frozen_string_literal: true

require "yaml"

module QuestionnaireEngine
  LoadedDocument = Struct.new(:path, :payload, keyword_init: true)

  class QuestionnaireLoader
    def load_questionnaires(paths)
      paths.map { |path| load_questionnaire(path) }
    end

    def load_questionnaire(path)
      LoadedDocument.new(path: path, payload: load_yaml(path))
    end

    def load_responses(path)
      load_yaml(path)
    end

    private

    def load_yaml(path)
      YAML.safe_load_file(path, aliases: false)
    rescue Psych::Exception, Errno::ENOENT => e
      raise ConfigurationLoadError, "Unable to load YAML file #{path}: #{e.message}"
    end
  end
end
