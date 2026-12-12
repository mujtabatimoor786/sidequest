class AddOpenToAllToEvents < ActiveRecord::Migration[8.1]
  # Off by default: a plan stays inside its group until the organiser opens it
  def change
    add_column :events, :open_to_all, :boolean, default: false, null: false
  end
end
