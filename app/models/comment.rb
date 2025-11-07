class Comment < ApplicationRecord
  # Associations
  belongs_to :task
  belongs_to :user

  # Validations
  validates :content, presence: true, length: { minimum: 1, maximum: 5000 }
  validates :task, presence: true
  validates :user, presence: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :for_task, ->(task) { where(task: task) }
  scope :by_user, ->(user) { where(user: user) }
end
