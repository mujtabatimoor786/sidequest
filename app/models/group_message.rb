class GroupMessage < ApplicationRecord
  belongs_to :group_chat
  belongs_to :participant

  # Everyone with the chat open sees it at once
  after_create_commit -> { broadcast_append_to group_chat, target: "messages" }

  validates :content, presence: true, length: { maximum: 1000 }
end
