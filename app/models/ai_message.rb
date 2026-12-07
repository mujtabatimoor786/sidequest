class AiMessage < ApplicationRecord
  ROLES = %w[user assistant].freeze

  belongs_to :ai_chat

  validates :role, inclusion: { in: ROLES }
  validates :content, presence: true
end
