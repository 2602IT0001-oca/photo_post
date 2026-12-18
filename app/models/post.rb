class Post < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  validates :title,
            presence: true,
            length: { maximum: 20 }

  validates :content,
            length: { maximum: 200 }

  validate :validate_image

  private

  def validate_image
    return unless image.attached?

    unless image.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:image, "はJPEG、PNG、WebP形式を選択してください")
    end

    if image.byte_size > 5.megabytes
      errors.add(:image, "は5MB以下にしてください")
    end
  end
end
