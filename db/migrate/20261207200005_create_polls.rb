class CreatePolls < ActiveRecord::Migration[7.1]
  def change
    create_table :polls do |t|
      t.references :event, null: false, foreign_key: true, index: { unique: true }
      t.datetime :closes_at
      t.timestamps
    end

    create_table :poll_options do |t|
      t.references :poll,     null: false, foreign_key: true
      t.references :activity, null: false, foreign_key: true
      t.timestamps
    end

    create_table :poll_votes do |t|
      t.references :poll,        null: false, foreign_key: true
      t.references :poll_option, null: false, foreign_key: true
      t.references :participant, null: false, foreign_key: true
      t.timestamps
    end
    # One vote per person per poll
    add_index :poll_votes, %i[poll_id participant_id], unique: true
  end
end
