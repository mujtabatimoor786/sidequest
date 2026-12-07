class CreateActivities < ActiveRecord::Migration[7.1]
  def change
    create_table :activities do |t|
      t.references :event, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :price_per_person
      t.integer :duration_minutes
      t.string :location
      t.timestamps
    end

    # The winning activity once the vote is closed
    add_reference :events, :activity, foreign_key: true
  end
end
