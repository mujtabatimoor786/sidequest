class GroupChat < ApplicationRecord
  belongs_to :event
  has_many :group_messages, dependent: :destroy
end
