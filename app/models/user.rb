class User < ApplicationRecord
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable

  has_many :posts, dependent: :destroy

  has_one_attached :icon

  normalizes :name, with: ->(name) { name.strip }

  validates :name,
            presence: true,
            length: { maximum: 20 },
            uniqueness: true

  validate :validate_icon

  private

  def validate_icon
    return unless icon.attached?

    unless icon.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:icon, "はJPEG、PNG、WebP形式を選択してください")
    end

    if icon.byte_size > 5.megabytes
      errors.add(:icon, "は5MB以下にしてください")
    end
  end
end
