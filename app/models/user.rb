class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Role enum
  enum :role, { member: 0, manager: 1, admin: 2 }

  # Associations
  has_many :created_tasks, class_name: "Task", foreign_key: "creator_id", dependent: :destroy
  has_many :assigned_tasks, class_name: "Task", foreign_key: "assignee_id", dependent: :nullify
  has_many :comments, dependent: :destroy

  # Validations
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true

  # Callbacks
  before_save :ensure_authentication_token

  # Methods
  def full_name
    "#{first_name} #{last_name}".strip.presence || email
  end

  def admin?
    role == "admin"
  end

  def manager?
    role == "manager"
  end

  def member?
    role == "member"
  end

  def generate_authentication_token!
    self.authentication_token = Devise.friendly_token
    save!
    authentication_token
  end

  private

  def ensure_authentication_token
    self.authentication_token ||= Devise.friendly_token if authentication_token.blank?
  end
end
