#!/usr/bin/env ruby
# frozen_string_literal: true

begin
  require "bundler/setup"
rescue LoadError
  # Dependencies may already be available in the current Ruby environment.
end

require "optparse"
require_relative "lib/questionnaire_engine"

options = {
  schema: File.expand_path("schema/questionnaire.schema.json", __dir__)
}

OptionParser.new do |parser|
  parser.banner = "Usage: ruby questionnaire.rb --config path1.yaml,path2.yaml --responses responses.yaml"

  parser.on("--config PATHS", "Comma-separated questionnaire YAML files") do |value|
    options[:config_paths] = value.split(",").map(&:strip)
  end

  parser.on("--responses PATH", "User response YAML file") do |value|
    options[:responses_path] = value
  end

  parser.on("--schema PATH", "Questionnaire JSON Schema path") do |value|
    options[:schema] = value
  end
end.parse!

if options[:config_paths].nil? || options[:config_paths].empty?
  warn "Missing required --config option"
  exit 1
end

if options[:responses_path].nil? || options[:responses_path].empty?
  warn "Missing required --responses option"
  exit 1
end

loader = QuestionnaireEngine::QuestionnaireLoader.new
validator = QuestionnaireEngine::SchemaValidator.new(schema_path: options[:schema])
compiler = QuestionnaireEngine::QuestionnaireCompiler.new
analyzer = QuestionnaireEngine::StaticAnalyzer.new
evaluator = QuestionnaireEngine::QuestionnaireEvaluator.new
renderer = QuestionnaireEngine::TerminalRenderer.new

loaded_documents = loader.load_questionnaires(options[:config_paths])
loaded_documents.each do |document|
  validator.validate!(document.payload, source: document.path)
end

questionnaires = compiler.compile_all(loaded_documents.map(&:payload))
analyzer.validate!(questionnaires)
responses = loader.load_responses(options[:responses_path])
evaluation = evaluator.evaluate(questionnaires: questionnaires, responses: responses)

puts renderer.render(evaluation)
