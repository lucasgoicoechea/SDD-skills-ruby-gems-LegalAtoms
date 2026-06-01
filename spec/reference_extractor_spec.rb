# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::ReferenceExtractor do
  it "extracts stable question paths from labels" do
    references = described_class.new.references_in(
      "What is {{ personal_information.name }}'s alias for {{ about_the_situation.situation }}?"
    )

    expect(references).to eq([
      "personal_information.name",
      "about_the_situation.situation"
    ])
  end
end
