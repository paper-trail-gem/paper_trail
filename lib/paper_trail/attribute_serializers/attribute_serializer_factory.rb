# frozen_string_literal: true

require "paper_trail/type_serializers/postgres_array_serializer"

module PaperTrail
  module AttributeSerializers
    # Values returned by some Active Record serializers are
    # not suited for writing JSON to a text column. This factory
    # replaces certain default Active Record serializers
    # with custom PaperTrail ones.
    #
    # @api private
    module AttributeSerializerFactory
      class << self
        # @api private
        def for(klass, attr)
          active_record_serializer = klass.type_for_attribute(attr)
          if ar_pg_array?(active_record_serializer)
            TypeSerializers::PostgresArraySerializer.new(
              active_record_serializer.subtype,
              active_record_serializer.delimiter
            )
          else
            active_record_serializer
          end
        end

        private

        # @api private
        def ar_pg_array?(obj)
          if defined?(::ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array)
            without_normalization(obj).instance_of?(
              ::ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Array
            )
          else
            false
          end
        end

        # `normalizes` wraps the attribute's type in a `NormalizedValueType`,
        # which delegates to the original type, `cast_type`.
        #
        # @api private
        def without_normalization(obj)
          normalized_value_type?(obj) ? obj.cast_type : obj
        end

        # @api private
        def normalized_value_type?(obj)
          if defined?(::ActiveModel::Attributes::Normalization::NormalizedValueType)
            # Rails >= 8.1
            obj.instance_of?(::ActiveModel::Attributes::Normalization::NormalizedValueType)
          elsif defined?(::ActiveRecord::Normalization::NormalizedValueType)
            # Rails 7.1 - 8.0
            obj.instance_of?(::ActiveRecord::Normalization::NormalizedValueType)
          else
            false
          end
        end
      end
    end
  end
end
