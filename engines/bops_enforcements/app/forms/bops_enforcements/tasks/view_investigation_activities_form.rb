# frozen_string_literal: true

module BopsEnforcements
  module Tasks
    class ViewInvestigationActivitiesForm < Form
      include DateValidateable

      self.task_actions = %w[edit_activity remove_activity]

      attribute :category, :string
      attribute :other_category, :string
      attribute :activity_date, :datetime
      attribute :title, :string
      attribute :details, :string
      attribute :documents, array: true
      attribute :followup_date, :datetime
      attribute :next_steps, :string

      with_options on: :edit_activity do
        validates :other_category, presence: true, if: -> { category == "other" }
        validates :activity_date, presence: true, date: {on_or_before: :current}
      end

      after_initialize do
        activity_id = @params.dig("tasks_view_investigation_activities_form", "activity_id") || @params[:id]

        if activity_id
          @activity = enforcement.activities.find(activity_id)
          self.category = @activity.category
          self.other_category = @activity.other_category
          self.activity_date = @activity.activity_date
          self.title = @activity.title
          self.details = @activity.details
          self.documents = @activity.documents
        end
      end

      attr_reader :activity

      def form_params(params)
        params.fetch(param_key, {}).permit(
          attributes.except(:documents).keys,
          documents: []
        )
      end

      def activities
        enforcement.activities.investigations.order(activity_date: :desc)
      end

      private

      def edit_activity
        activity.update!(attributes)
      end

      def remove_activity
        activity.delete
      end
    end
  end
end
