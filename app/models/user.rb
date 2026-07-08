class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :created_leagues, class_name: "League", foreign_key: :creator_id, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :leagues, through: :memberships
  has_many :submissions, dependent: :destroy
  has_many :votes, dependent: :destroy
  has_many :comments, dependent: :destroy

  # Avatar upload. Works in development today; production keeps uploads on
  # ephemeral disk until persistent storage (e.g. Cloudflare R2) is
  # configured in config/storage.yml. The shared/avatar partial falls back
  # to generated initials whenever no avatar is attached.
  has_one_attached :avatar do |attachable|
    attachable.variant :thumb, resize_to_fill: [ 96, 96 ]
  end

  AVATAR_CONTENT_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze
  AVATAR_MAX_BYTES = 2.megabytes

  validates :display_name, uniqueness: { case_sensitive: false },
    length: { maximum: 30 }, allow_blank: true
  validate :avatar_format

  private

  def avatar_format
    return unless avatar.attached?

    unless AVATAR_CONTENT_TYPES.include?(avatar.blob.content_type)
      errors.add(:avatar, "must be a PNG, JPEG, WebP, or GIF")
    end
    if avatar.blob.byte_size > AVATAR_MAX_BYTES
      errors.add(:avatar, "must be smaller than 2 MB")
    end
  end
end
