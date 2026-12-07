class CreateChats < ActiveRecord::Migration[7.1]
  def change
    # Planning assistant (AI) chat — one per event
    create_table :ai_chats do |t|
      t.references :event, null: false, foreign_key: true, index: { unique: true }
      t.timestamps
    end

    create_table :ai_messages do |t|
      t.references :ai_chat, null: false, foreign_key: true
      t.string :role, null: false # "user" or "assistant"
      t.text :content, null: false
      t.timestamps
    end

    # Group chat between friends — one per event
    create_table :group_chats do |t|
      t.references :event, null: false, foreign_key: true, index: { unique: true }
      t.timestamps
    end

    create_table :group_messages do |t|
      t.references :group_chat,  null: false, foreign_key: true
      t.references :participant, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end
  end
end
