require "rails/generators"
require "rails/generators/generated_attribute"

module CrudPattern
  class CrudPatternGenerator < Rails::Generators::NamedBase
    source_root File.expand_path("templates", __dir__)

    argument :attributes, type: :array, default: [], banner: "field:type field:type"

    class_option :pattern,
      type: :string,
      default: "page",
      aliases: "-p",
      desc: "CRUD screen pattern: page, modal, inline"

    def validate_options
      unless %w[page modal inline].include?(pattern)
        raise Thor::Error, "Unknown pattern '#{pattern}'. Use page, modal, or inline."
      end

      if generated_attributes.empty?
        raise Thor::Error, "At least one attribute is required. Example: bin/rails g crud_pattern Post title:string body:text"
      end
    end

    def create_model
      return if File.exist?(Rails.root.join("app/models/#{file_name}.rb"))

      generate "model", [name, *attribute_definitions]
    end

    def create_controller
      template "#{pattern}/controller.rb.tt", "app/controllers/#{plural_name}_controller.rb"
    end

    def create_views
      directory "#{pattern}/views", "app/views/#{plural_name}"
    end

    def add_route
      if pattern == "inline"
        route "resources :#{plural_name}, only: %i[ index create update destroy ]"
      else
        route "resources :#{plural_name}"
      end
    end

    private

      def pattern
        options[:pattern]
      end

      def generated_attributes
        @generated_attributes ||= attributes.map do |attribute|
          attribute.is_a?(Rails::Generators::GeneratedAttribute) ? attribute : Rails::Generators::GeneratedAttribute.parse(attribute)
        end
      end

      def attribute_definitions
        generated_attributes.map { |attribute| "#{attribute.name}:#{attribute.type}" }
      end

      def permitted_attributes
        generated_attributes.map { |attribute| ":#{attribute.name}" }.join(", ")
      end

      def field_input(attribute, form_builder: "form")
        case attribute.type
        when :boolean
          %(#{form_builder}.check_box :#{attribute.name}, class: "form-check-input")
        when :text
          %(#{form_builder}.text_area :#{attribute.name}, class: "form-control", rows: 5)
        when :integer, :float, :decimal
          %(#{form_builder}.number_field :#{attribute.name}, class: "form-control")
        when :date
          %(#{form_builder}.date_field :#{attribute.name}, class: "form-control")
        when :datetime, :time
          %(#{form_builder}.datetime_field :#{attribute.name}, class: "form-control")
        else
          %(#{form_builder}.text_field :#{attribute.name}, class: "form-control")
        end
      end

      def inline_field_input(attribute)
        name = %(#{singular_name}[#{attribute.name}])
        value = %(#{singular_name}.#{attribute.name})

        case attribute.type
        when :boolean
          %(safe_join([hidden_field_tag("#{name}", "0", form: form_id), check_box_tag("#{name}", "1", #{singular_name}.#{attribute.name}, form: form_id, class: "form-check-input")]))
        when :text
          %(text_area_tag "#{name}", #{singular_name}.#{attribute.name}, form: form_id, class: "form-control crud-inline-input", rows: 2)
        when :integer, :float, :decimal
          %(number_field_tag "#{name}", #{value}, form: form_id, class: "form-control crud-inline-input")
        when :date
          %(date_field_tag "#{name}", #{value}, form: form_id, class: "form-control crud-inline-input")
        when :datetime, :time
          %(datetime_field_tag "#{name}", #{value}, form: form_id, class: "form-control crud-inline-input")
        else
          %(text_field_tag "#{name}", #{value}, form: form_id, class: "form-control crud-inline-input")
        end
      end

      def inline_new_field_input(attribute)
        name = %(#{singular_name}[#{attribute.name}])

        case attribute.type
        when :boolean
          %(safe_join([hidden_field_tag("#{name}", "0", form: form_id), check_box_tag("#{name}", "1", false, form: form_id, class: "form-check-input")]))
        when :text
          %(text_area_tag "#{name}", nil, form: form_id, class: "form-control crud-inline-input", rows: 2)
        when :integer, :float, :decimal
          %(number_field_tag "#{name}", nil, form: form_id, class: "form-control crud-inline-input")
        when :date
          %(date_field_tag "#{name}", nil, form: form_id, class: "form-control crud-inline-input")
        when :datetime, :time
          %(datetime_field_tag "#{name}", nil, form: form_id, class: "form-control crud-inline-input")
        else
          %(text_field_tag "#{name}", nil, form: form_id, class: "form-control crud-inline-input")
        end
      end

      def searchable_attributes
        generated_attributes.select { |attribute| %i[string text].include?(attribute.type) }
      end

      def keyword_predicate
        attributes = searchable_attributes.presence || generated_attributes.first(1)
        "#{attributes.map(&:name).join("_or_")}_cont"
      end

      def keyword_label
        searchable_attributes.presence&.map { |attribute| attribute.name.humanize }&.join(" / ") || generated_attributes.first.name.humanize
      end

      def active_predicate
        boolean_attribute ? ":#{boolean_attribute.name}_eq" : "nil"
      end

      def active_label
        boolean_attribute&.name&.humanize || "Active"
      end

      def boolean_attribute
        @boolean_attribute ||= generated_attributes.find { |attribute| attribute.type == :boolean }
      end
  end
end
