class User < ApplicationRecord
  # Devise: sign up, log in / log out, remember me, forgot password
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :members, dependent: :destroy
  has_many :regular_members, -> { regular }, class_name: "Member"
  has_many :groups, through: :regular_members

  validates :name, presence: true, length: { maximum: 40 }

  def display_name
    name.presence || email.split("@").first.capitalize
  end

  def initial
    display_name.first.upcase
  end
end
