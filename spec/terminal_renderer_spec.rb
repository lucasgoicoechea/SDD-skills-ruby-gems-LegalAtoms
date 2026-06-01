# frozen_string_literal: true

require "spec_helper"

RSpec.describe QuestionnaireEngine::TerminalRenderer do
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
  let(:evaluation) do
    QuestionnaireEngine::QuestionnaireEvaluator.new.evaluate(
      questionnaires: questionnaires,
      responses: responses
    )
  end
  let(:output) { described_class.new.render(evaluation) }

  it "renders questionnaire headings and visible questions" do
    expect(output).to include("**Personal Information**")
    expect(output).to include("**About The Situation**")
    expect(output).to include("1. What is the respondent's name? (text question)")
    expect(output).to include("2. What is Sam's date of birth? (text question)")
  end

  it "does not render hidden questions" do
    expect(output).not_to include("What country do you live in?")
  end

  it "renders answers, text constraints, selected options, and visibility annotations" do
    expect(output).to include("   Answer: Sam")
    expect(output).to include("   You can enter at least <1> characters and at most <100> characters.")
    expect(output).to include("   - (x) Female (value: 'female')")
    expect(output).to include("   - [x] Other (value: '_'): Pacific Islander")
    expect(output).to include("   <AND Visible> Do you live in the US?: true")
    expect(output).to include("   <AND Visible> Which situation best applies to Sam?: 'dv'")
    expect(output).to include("   <OR Visible> Which situation best applies to Sam?: 'dv'")
    expect(output).to include("   <NOT Visible> Do you live in the US?: false")
  end

  it "renders dropdown visibility before dropdown options" do
    visibility_index = output.index("   <AND Visible> Do you live in the US?: true")
    option_index = output.index("   - < > California (value: 'ca')")

    expect(visibility_index).to be < option_index
  end

  it "renders repeatable group response items" do
    expect(output).to include("7. List each child. (repeating group question)")
    expect(output).to include("   Child 1:")
    expect(output).to include("   - Child name: Alex")
    expect(output).to include("   Child 2:")
    expect(output).to include("   - Child school: Washington School")
  end
end

