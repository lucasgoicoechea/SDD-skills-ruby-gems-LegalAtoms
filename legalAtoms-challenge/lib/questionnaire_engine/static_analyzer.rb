# frozen_string_literal: true

require "set"

module QuestionnaireEngine
  AnalysisIssue = Struct.new(:code, :path, :message, :dependency_path, keyword_init: true) do
    def to_s
      location = path ? "#{path}: " : ""
      dependency = dependency_path ? " (dependency: #{dependency_path})" : ""
      "#{location}#{code} - #{message}#{dependency}"
    end
  end

  class AnalysisResult
    attr_reader :issues

    def initialize(issues: [])
      @issues = issues.freeze
    end

    def ok?
      issues.empty?
    end
  end

  class StaticAnalyzer
    def initialize(reference_extractor: ReferenceExtractor.new)
      @reference_extractor = reference_extractor
    end

    def analyze(questionnaires)
      questions = questionnaires.flat_map(&:all_questions)
      questions_by_path = build_question_index(questions)
      issues = []

      questions.each do |question|
        analyze_label_references(question, questions_by_path, issues)
        analyze_visibility(question, questions_by_path, issues)
      end

      issues.concat(analyze_cycles(questions, questions_by_path))

      AnalysisResult.new(issues: issues)
    end

    def validate!(questionnaires)
      result = analyze(questionnaires)
      raise StaticAnalysisError.new(issues: result.issues) unless result.ok?

      result
    end

    private

    attr_reader :reference_extractor

    def build_question_index(questions)
      questions.each_with_object({}) do |question, index|
        index[question.path] = question
      end
    end

    def analyze_label_references(question, questions_by_path, issues)
      references = reference_extractor.references_in(question.label)

      references.each do |reference_path|
        normalized_path = normalize_path(reference_path)
        next if questions_by_path.key?(normalized_path)

        issues << AnalysisIssue.new(
          code: "unknown_label_reference",
          path: question.path,
          dependency_path: reference_path,
          message: "Label reference does not match a configured question path"
        )
      end
    end

    def analyze_visibility(question, questions_by_path, issues)
      collect_value_checks(question.visibility).each do |condition|
        normalized_path = normalize_path(condition.question_path)
        target = questions_by_path[normalized_path]

        if target.nil?
          issues << AnalysisIssue.new(
            code: "unknown_condition_target",
            path: question.path,
            dependency_path: condition.question_path,
            message: "Visibility condition target does not match a configured question path"
          )
          next
        end

        next if compatible_condition_value?(target, condition.expected_value)

        issues << AnalysisIssue.new(
          code: "incompatible_condition_value",
          path: question.path,
          dependency_path: condition.question_path,
          message: "Visibility condition value is incompatible with target question type #{target.type}"
        )
      end
    end

    def collect_value_checks(condition)
      case condition
      when nil
        []
      when Conditions::ValueCheckCondition
        [condition]
      when Conditions::AndCondition, Conditions::OrCondition
        condition.conditions.flat_map { |child| collect_value_checks(child) }
      when Conditions::NotCondition
        collect_value_checks(condition.condition)
      else
        []
      end
    end

    def compatible_condition_value?(target, expected_value)
      case target.type
      when "text"
        expected_value.is_a?(String)
      when "boolean"
        expected_value == true || expected_value == false
      when "radio", "dropdown", "checkbox"
        target.options.map(&:value).include?(expected_value)
      when "repeating_group"
        false
      else
        true
      end
    end

    def analyze_cycles(questions, questions_by_path)
      graph = build_dependency_graph(questions, questions_by_path)
      cycles = detect_cycles(graph)

      cycles.map do |cycle|
        AnalysisIssue.new(
          code: "dependency_cycle",
          path: cycle.first,
          dependency_path: cycle.join(" -> "),
          message: "Question dependencies contain a cycle"
        )
      end
    end

    def build_dependency_graph(questions, questions_by_path)
      questions.each_with_object({}) do |question, graph|
        dependencies = reference_extractor.references_in(question.label)
        dependencies += Array(question.visibility&.dependencies)
        normalized_dependencies = dependencies.map { |path| normalize_path(path) }.select { |path| questions_by_path.key?(path) }

        graph[question.path] = normalized_dependencies.uniq
      end
    end

    def detect_cycles(graph)
      permanent = Set.new
      temporary = Set.new
      stack = []
      cycles = []
      cycle_keys = Set.new

      graph.each_key do |node|
        visit(node, graph, permanent, temporary, stack, cycles, cycle_keys)
      end

      cycles
    end

    def visit(node, graph, permanent, temporary, stack, cycles, cycle_keys)
      return if permanent.include?(node)

      if temporary.include?(node)
        cycle_start = stack.index(node)
        cycle = stack[cycle_start..] + [node]
        cycle_key = canonical_cycle_key(cycle)
        unless cycle_keys.include?(cycle_key)
          cycles << cycle
          cycle_keys << cycle_key
        end
        return
      end

      temporary << node
      stack << node

      Array(graph[node]).each do |dependency|
        visit(dependency, graph, permanent, temporary, stack, cycles, cycle_keys)
      end

      stack.pop
      temporary.delete(node)
      permanent << node
    end

    def canonical_cycle_key(cycle)
      nodes = cycle[0...-1]
      rotations = nodes.each_index.map { |index| nodes.rotate(index).join("|") }
      rotations.min
    end

    def normalize_path(path)
      path.to_s.gsub(/\[[0-9]+\]/, "")
    end
  end
end
