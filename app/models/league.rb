class League < ApplicationRecord
  belongs_to :creator, class_name: "User"
  has_many :memberships, dependent: :destroy
  has_many :members, through: :memberships, source: :user
  has_many :rounds, dependent: :destroy
  has_many :messages, as: :messageable, dependent: :destroy

  validates :name, presence: true
  validates :invite_code, uniqueness: true, allow_nil: true

  before_create :generate_invite_code

  scope :publicly_visible, -> { where(public: true) }

  def current_round
    rounds.order(round_number: :desc).first
  end

  private

  def generate_invite_code
    self.invite_code ||= SecureRandom.alphanumeric(8).upcase
  end
end
