# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::SchemaValidator do
  let(:loader) { QuestionnaireEngine::QuestionnaireLoader.new }
  let(:validator) { described_class.new(schema_path: "schema/questionnaire.schema.json") }

  it "accepts the questionnaire configuration files" do
    documents = loader.load_questionnaires([
      "config/personal_information.yaml",
      "config/about_the_situation.yaml"
    ])

    expect do
      documents.each { |document| validator.validate!(document.payload, source: document.path) }
    end.not_to raise_error
  end
end
