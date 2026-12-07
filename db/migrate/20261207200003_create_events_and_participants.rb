class CreateEventsAndParticipants < ActiveRecord::Migration[7.1]
  def change
    create_table :events do |t|
      t.references :group, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :status, null: false, default: 0 # collecting, ideas, voting, confirmed
      t.datetime :starts_at
      t.string :location
      t.timestamps
    end

    create_table :participants do |t|
      t.references :member, null: false, foreign_key: true
      t.references :event,  null: false, foreign_key: true
      t.text :preferences
      t.integer :budget # euros per person
      t.integer :status, null: false, default: 0 # invited, going, declined
      t.timestamps
    end
    add_index :participants, %i[member_id event_id], unique: true

    create_table :availabilities do |t|
      t.references :participant, null: false, foreign_key: true
      t.date :available_on, null: false
      t.time :from_time
      t.time :to_time
      t.timestamps
    end
    add_index :availabilities, %i[participant_id available_on], unique: true
  end
end
