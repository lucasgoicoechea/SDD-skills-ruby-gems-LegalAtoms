# frozen_string_literal: true

module QuestionnaireEngine
  class TerminalRenderer
    INDENT = "   "

    def render(evaluation)
      @questions_by_path = index_questions(evaluation)
      @active_answers = evaluation.active_answers
      lines = []

      evaluation.questionnaires.each_with_index do |questionnaire, questionnaire_index|
        lines << "" unless questionnaire_index.zero?
        lines << "**#{questionnaire.title}**"
        lines << ""

        visible_top_level_questions(questionnaire).each_with_index do |question, index|
          lines.concat(render_question(question, index + 1))
          lines << ""
        end

        lines.pop while lines.last == ""
      end

      "#{lines.join("\n")}\n"
    end

    private

    attr_reader :questions_by_path, :active_answers

    def index_questions(evaluation)
      evaluation.questionnaires.flat_map { |questionnaire| flatten(questionnaire.questions) }.each_with_object({}) do |question, index|
        index[question.path] = question
      end
    end

    def flatten(questions)
      questions.flat_map { |question| [question] + flatten(question.children) }
    end

    def visible_top_level_questions(questionnaire)
      questionnaire.questions.select(&:visible?)
    end

    def render_question(question, number)
      lines = ["#{number}. #{question.resolved_label} (#{type_label(question)} question)"]

      case question.type
      when "text"
        lines.concat(render_text(question))
        lines.concat(render_visibility(question.definition.visibility))
      when "dropdown"
        lines.concat(render_visibility(question.definition.visibility))
        lines.concat(render_options(question))
      when "boolean"
        lines.concat(render_boolean(question))
        lines.concat(render_visibility(question.definition.visibility))
      when "radio", "checkbox"
        lines.concat(render_options(question))
        lines.concat(render_visibility(question.definition.visibility))
      when "repeating_group"
        lines.concat(render_repeating_group(question))
        lines.concat(render_visibility(question.definition.visibility))
      end

      lines
    end

    def render_text(question)
      lines = []
      lines << "#{INDENT}Answer: #{question.answer}" unless blank?(question.answer)

      constraint = text_constraint(question.definition)
      lines << "#{INDENT}#{constraint}" if constraint
      lines
    end

    def text_constraint(definition)
      min = definition.min_length
      max = definition.max_length

      return "You can enter at least <#{min}> characters and at most <#{max}> characters." if min && max
      return "You can enter at least <#{min}> characters." if min
      return "You can enter at most <#{max}> characters." if max

      nil
    end

    def render_boolean(question)
      [
        option_line(marker: question.answer == true ? "x" : " ", label: "Yes", value: true, wrapper: :radio),
        option_line(marker: question.answer == false ? "x" : " ", label: "No", value: false, wrapper: :radio)
      ]
    end

    def render_options(question)
      question.definition.options.map do |option|
        selected = selected_option?(question, option)
        line = case question.type
               when "checkbox"
                 option_line(marker: selected ? "x" : " ", label: option.label, value: option.value, wrapper: :checkbox)
               when "dropdown"
                 option_line(marker: selected ? "x" : " ", label: option.label, value: option.value, wrapper: :dropdown)
               else
                 option_line(marker: selected ? "x" : " ", label: option.label, value: option.value, wrapper: :radio)
               end

        append_other_text(line, question, option, selected)
      end
    end

    def option_line(marker:, label:, value:, wrapper:)
      formatted_marker = case wrapper
                         when :checkbox then "[#{marker}]"
                         when :dropdown then "<#{marker}>"
                         else "(#{marker})"
                         end

      "#{INDENT}- #{formatted_marker} #{label} (value: #{format_value(value)})"
    end

    def selected_option?(question, option)
      case question.type
      when "checkbox"
        selected_values = Array(question.answer && (question.answer["selected"] || question.answer[:selected]))
        selected_values.include?(option.value)
      else
        question.answer == option.value
      end
    end

    def append_other_text(line, question, option, selected)
      return line unless selected && option.metadata[:kind] == "other"

      other_text = question.answer && (question.answer["other_text"] || question.answer[:other_text])
      return line if blank?(other_text)

      "#{line}: #{other_text}"
    end

    def render_repeating_group(question)
      items = Array(question.answer)
      return ["#{INDENT}No items provided."] if items.empty?

      items.each_with_index.flat_map do |item, index|
        render_repeating_item(question, item, index)
      end
    end

    def render_repeating_item(question, item, index)
      item_label = question.definition.item_label || "Item"
      lines = ["#{INDENT}#{item_label} #{index + 1}:"]

      question.children.select(&:visible?).each do |child|
        answer = item[child.definition.id] || item[child.definition.id.to_sym]
        lines << "#{INDENT}- #{child.resolved_label}: #{blank?(answer) ? '[missing]' : answer}"
      end

      lines
    end

    def render_visibility(condition, prefix: "Visible")
      case condition
      when nil
        []
      when Conditions::ValueCheckCondition
        [render_value_check(condition, prefix)]
      when Conditions::AndCondition
        condition.conditions.flat_map { |child| render_visibility(child, prefix: "AND Visible") }
      when Conditions::OrCondition
        condition.conditions.flat_map { |child| render_visibility(child, prefix: "OR Visible") }
      when Conditions::NotCondition
        render_visibility(condition.condition, prefix: "NOT Visible")
      else
        []
      end
    end

    def render_value_check(condition, prefix)
      target = questions_by_path[normalize_path(condition.question_path)]
      label = target ? target.resolved_label : condition.question_path

      "#{INDENT}<#{prefix}> #{label}: #{format_value(condition.expected_value)}"
    end

    def type_label(question)
      question.type.tr("_", " ")
    end

    def format_value(value)
      case value
      when true then "true"
      when false then "false"
      when nil then "null"
      when Numeric then value.to_s
      else "'#{value}'"
      end
    end

    def normalize_path(path)
      path.to_s.gsub(/\[[0-9]+\]/, "")
    end

    def blank?(value)
      value.nil? || (value.respond_to?(:empty?) && value.empty?)
    end
  end
end
