# frozen_string_literal: true

class AddFieldsToEnforcementActivity < ActiveRecord::Migration[8.1]
  def change
    add_column :enforcement_activities, :followup_date, :date
    add_column :enforcement_activities, :next_steps, :text
  end
end
