class GroupMessage < ApplicationRecord
  belongs_to :group_chat
  belongs_to :participant

  validates :content, presence: true, length: { maximum: 1000 }
end
