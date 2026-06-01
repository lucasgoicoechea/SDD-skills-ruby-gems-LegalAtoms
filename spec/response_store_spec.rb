# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::ResponseStore do
  let(:responses) do
    QuestionnaireEngine::QuestionnaireLoader.new.load_responses("config/user_response.yaml")
  end

  it "reads nested answers by stable path" do
    store = described_class.new(responses)

    expect(store.answer_for("personal_information.name")).to eq("Sam")
    expect(store.answer_for("personal_information.children[0].name")).to eq("Alex")
  end
end
