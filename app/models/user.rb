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
end
