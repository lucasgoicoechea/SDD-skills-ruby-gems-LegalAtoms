# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::QuestionnaireCompiler do
  let(:loader) { QuestionnaireEngine::QuestionnaireLoader.new }
  let(:documents) do
    loader.load_questionnaires([
      "config/personal_information.yaml",
      "config/about_the_situation.yaml"
    ])
  end

  it "compiles questionnaire definitions with stable paths" do
    questionnaires = described_class.new.compile_all(documents.map(&:payload))

    expect(questionnaires.map(&:id)).to eq(%w[personal_information about_the_situation])
    expect(questionnaires.first.question_paths).to include(
      "personal_information.name",
      "personal_information.alias",
      "personal_information.children.name"
    )
  end

  it "expands preset options during compilation" do
    questionnaire = described_class.new.compile(documents.first.payload)
    gender = questionnaire.all_questions.find { |question| question.path == "personal_information.gender" }

    expect(gender.options.map(&:value)).to eq(%w[male female x])
  end

  it "appends checkbox special options during compilation" do
    questionnaire = described_class.new.compile(documents.first.payload)
    ethnicities = questionnaire.all_questions.find { |question| question.path == "personal_information.ethnicities" }

    expect(ethnicities.options.map(&:value)).to include("_", "none_of_the_above")
  end

  it "compiles recursive visibility conditions" do
    questionnaire = described_class.new.compile(documents.last.payload)
    state = questionnaire.all_questions.find { |question| question.path == "about_the_situation.state" }
    urgent_support_resources = questionnaire.all_questions.find do |question|
      question.path == "about_the_situation.urgent_support_resources"
    end

    expect(state.visibility.dependencies).to eq([
      "about_the_situation.lives_in_us",
      "about_the_situation.situation"
    ])
    expect(urgent_support_resources.visibility.dependencies).to eq([
      "about_the_situation.situation",
      "about_the_situation.lives_in_us"
    ])
  end
end

