# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::QuestionnaireEvaluator do
  let(:loader) { QuestionnaireEngine::QuestionnaireLoader.new }
  let(:compiler) { QuestionnaireEngine::QuestionnaireCompiler.new }
  let(:questionnaires) do
    compiler.compile_all(
      loader.load_questionnaires([
        "config/personal_information.yaml",
        "config/about_the_situation.yaml"
      ]).map(&:payload)
    )
  end
  let(:responses) { loader.load_responses("config/user_response.yaml") }

  it "evaluates visible questions" do
    result = described_class.new.evaluate(questionnaires: questionnaires, responses: responses)

    expect(result.visible_questions.map(&:path)).to include(
      "personal_information.alias",
      "about_the_situation.state",
      "about_the_situation.urgent_support_resources"
    )
    expect(result.visible_questions.map(&:path)).not_to include("about_the_situation.country")
  end

  it "resolves label references from visible answered questions" do
    result = described_class.new.evaluate(questionnaires: questionnaires, responses: responses)
    date_of_birth = result.visible_questions.find { |question| question.path == "personal_information.date_of_birth" }

    expect(date_of_birth.resolved_label).to eq("What is Sam's date of birth?")
  end

  it "partitions hidden answers as inactive values" do
    result = described_class.new.evaluate(questionnaires: questionnaires, responses: responses)

    expect(result.active_answers).to include("about_the_situation.state" => "wa")
    expect(result.inactive_answers).to include("about_the_situation.country" => "ca")
  end

  it "keeps repeatable group item answers active when the group is visible" do
    result = described_class.new.evaluate(questionnaires: questionnaires, responses: responses)

    expect(result.active_answers).to include(
      "personal_information.children[0].name" => "Alex",
      "personal_information.children[1].school" => "Washington School"
    )
  end

  it "uses explicit placeholders for unanswered references" do
    changed_responses = Marshal.load(Marshal.dump(responses))
    changed_responses["personal_information"].delete("name")

    result = described_class.new.evaluate(questionnaires: questionnaires, responses: changed_responses)
    date_of_birth = result.visible_questions.find { |question| question.path == "personal_information.date_of_birth" }

    expect(date_of_birth.resolved_label).to eq("What is [missing: personal_information.name]'s date of birth?")
  end
end
