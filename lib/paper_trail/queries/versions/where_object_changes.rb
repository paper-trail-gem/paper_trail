# frozen_string_literal: true

module PaperTrail
  module Queries
    module Versions
      # For public API documentation, see `where_object_changes` in
      # `paper_trail/version_concern.rb`.
      # @api private
      class WhereObjectChanges
        # - version_model_class - The class that VersionConcern was mixed into.
        # - attributes - A `Hash` of attributes and values. See the public API
        #   documentation for details.
        # @api private
        def initialize(version_model_class, attributes)
          @version_model_class = version_model_class
          @attributes = attributes
        end

        # @api private
        def execute
          if PaperTrail.config.object_changes_adapter.respond_to?(:where_object_changes)
            return PaperTrail.config.object_changes_adapter.where_object_changes(
              @version_model_class, @attributes.deep_dup
            )
          end
          column_type = @version_model_class.columns_hash["object_changes"].type
          case column_type
          when :jsonb
            json_contains("object_changes @> ?")
          when :json
            if mysql?
              json_contains("JSON_CONTAINS(object_changes, ?)")
            else
              json
            end
          else
            raise UnsupportedColumnType.new(
              method: "where_object_changes",
              expected: "json or jsonb",
              actual: column_type
            )
          end
        end

        private

        # @api private
        def json
          predicates = []
          values = []
          @attributes.each do |field, value|
            predicates.push(
              "((object_changes->>? ILIKE ?) OR (object_changes->>? ILIKE ?))"
            )
            sanitized_value = @version_model_class.sanitize_sql_like(value.to_json)
            values.push(field, "[#{sanitized_value},%", field, "[%,#{sanitized_value}]%")
          end
          sql = predicates.join(" and ")
          @version_model_class.where(sql, *values)
        end

        # @api private
        def mysql?
          %w[mysql2 trilogy].include?(@version_model_class.connection_db_config.adapter)
        end

        # Each change is a pair of old and new values. Match either side of every pair.
        # @api private
        def json_contains(predicate)
          changes = @attributes.transform_values { |value| [value] }
          @version_model_class.where(predicate, changes.to_json)
        end
      end
    end
  end
end
