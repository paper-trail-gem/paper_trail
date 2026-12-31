# frozen_string_literal: true

require "paper_trail/events/base"

module PaperTrail
  module Events
    # See docs in `Base`.
    #
    # @api private
    class Destroy < Base
      # Return attributes of nascent `Version` record.
      #
      # @api private
      def data
        data = item_keys.merge!(
          event: @record.paper_trail_event || "destroy",
          whodunnit: PaperTrail.request.whodunnit
        )
        if record_object?
          data[:object] = recordable_object(false)
        end
        if record_object_changes?
          data[:object_changes] = prepare_object_changes(notable_changes)
        end
        merge_item_subtype_into(data)
        merge_metadata_into(data)
      end

      private

      # `item_type` is left out when the model uses `item_type: false`.
      def item_keys
        keys = { item_id: @record.id }
        if @record.class.paper_trail.version_class.item_type?
          keys[:item_type] = @record.class.base_class.name
        end
        keys
      end

      # Rails' implementation (eg. `@record.saved_changes`) returns nothing on
      # destroy, so we have to build the hash we want.
      #
      # @override
      def changes_in_latest_version
        @record.attributes.transform_values { |value| [value, nil] }
      end
    end
  end
end
