class Activity < ApplicationRecord
  belongs_to :event
  has_many :poll_options, dependent: :destroy

  validates :name, presence: true, length: { maximum: 80 }
  validates :price_per_person, :duration_minutes,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  def price_label
    price_per_person ? "€#{price_per_person} pp" : nil
  end

  def duration_label
    return nil unless duration_minutes
    return "#{duration_minutes} min" if duration_minutes < 60

    hours = duration_minutes / 60.0
    "#{hours % 1 == 0 ? hours.to_i : hours.round(1)}h"
  end
end
