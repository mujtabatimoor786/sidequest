class CreateGroupsAndMembers < ActiveRecord::Migration[7.1]
  def change
    create_table :groups do |t|
      t.string :name, null: false
      t.string :invite_token
      t.timestamps
    end
    add_index :groups, :invite_token, unique: true

    create_table :members do |t|
      t.references :user,  null: false, foreign_key: true
      t.references :group, null: false, foreign_key: true
      t.integer :role, null: false, default: 0 # 0 = member, 1 = organiser
      t.timestamps
    end
    add_index :members, %i[user_id group_id], unique: true
  end
end
