# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::StaticAnalyzer do
  let(:loader) { QuestionnaireEngine::QuestionnaireLoader.new }
  let(:compiler) { QuestionnaireEngine::QuestionnaireCompiler.new }

  def load_payload(path)
    loader.load_questionnaire(path).payload
  end

  def deep_copy(value)
    Marshal.load(Marshal.dump(value))
  end

  def compiled_questionnaires(*payloads)
    compiler.compile_all(payloads)
  end

  it "accepts the configured questionnaires" do
    questionnaires = compiled_questionnaires(
      load_payload("config/personal_information.yaml"),
      load_payload("config/about_the_situation.yaml")
    )

    result = described_class.new.analyze(questionnaires)

    expect(result).to be_ok
  end

  it "reports unknown label references" do
    payload = deep_copy(load_payload("config/personal_information.yaml"))
    payload["questions"].first["label"] = "Unknown {{ personal_information.missing }}"

    result = described_class.new.analyze(compiled_questionnaires(payload))

    expect(result.issues.map(&:code)).to include("unknown_label_reference")
    expect(result.issues.first.dependency_path).to eq("personal_information.missing")
  end

  it "reports unknown visibility condition targets" do
    payload = deep_copy(load_payload("config/personal_information.yaml"))
    alias_question = payload["questions"].find { |question| question["id"] == "alias" }
    alias_question["visibility"]["question"] = "personal_information.missing"

    result = described_class.new.analyze(compiled_questionnaires(payload))

    expect(result.issues.map(&:code)).to include("unknown_condition_target")
  end

  it "reports incompatible visibility condition values" do
    payload = deep_copy(load_payload("config/personal_information.yaml"))
    alias_question = payload["questions"].find { |question| question["id"] == "alias" }
    alias_question["visibility"]["equals"] = "yes"

    result = described_class.new.analyze(compiled_questionnaires(payload))

    expect(result.issues.map(&:code)).to include("incompatible_condition_value")
  end

  it "reports dependency cycles" do
    payload = deep_copy(load_payload("config/personal_information.yaml"))
    name_question = payload["questions"].find { |question| question["id"] == "name" }
    alias_question = payload["questions"].find { |question| question["id"] == "alias" }

    name_question["visibility"] = {
      "type" => "value_check",
      "question" => "personal_information.alias",
      "equals" => "Sammy"
    }
    alias_question["visibility"] = {
      "type" => "value_check",
      "question" => "personal_information.name",
      "equals" => "Sam"
    }

    result = described_class.new.analyze(compiled_questionnaires(payload))

    expect(result.issues.map(&:code)).to include("dependency_cycle")
  end

  it "raises a static analysis error in strict validation mode" do
    payload = deep_copy(load_payload("config/personal_information.yaml"))
    payload["questions"].first["label"] = "Unknown {{ personal_information.missing }}"

    expect do
      described_class.new.validate!(compiled_questionnaires(payload))
    end.to raise_error(QuestionnaireEngine::StaticAnalysisError)
  end
end
