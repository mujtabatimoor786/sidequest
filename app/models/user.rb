class User < ApplicationRecord
  # Devise: sign up, log in / log out, remember me, forgot password
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :members, dependent: :destroy
  has_many :groups, through: :members

  validates :name, presence: true, length: { maximum: 40 }

  def display_name
    name.presence || email.split("@").first.capitalize
  end

  def initial
    display_name.first.upcase
  end
end
