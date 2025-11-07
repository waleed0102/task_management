class Task < ApplicationRecord
  # Enums
  enum :status, { pending: 0, in_progress: 1, completed: 2, archived: 3 }
  enum :priority, { low: 0, medium: 1, high: 2, urgent: 3 }

  # Associations
  belongs_to :creator, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true
  has_many :comments, dependent: :destroy

  # Validations
  validates :title, presence: true, length: { maximum: 255 }
  validates :status, presence: true
  validates :priority, presence: true
  validates :creator, presence: true

  # Scopes
  scope :by_status, ->(status) { where(status: status) }
  scope :by_priority, ->(priority) { where(priority: priority) }
  scope :overdue, -> { where("due_date < ? AND status != ?", Time.current, statuses[:completed]) }
  scope :upcoming, ->(days = 7) { where("due_date BETWEEN ? AND ? AND status != ?", Time.current, days.days.from_now, statuses[:completed]) }
  scope :completed_between, ->(start_date, end_date) { where(status: :completed, completed_at: start_date..end_date) }
  scope :assigned_to, ->(user) { where(assignee: user) }
  scope :unassigned, -> { where(assignee_id: nil) }
  scope :created_by, ->(user) { where(creator: user) }
  scope :high_priority, -> { where(priority: [ :high, :urgent ]) }
  scope :active, -> { where(status: [ :pending, :in_progress ]) }
  scope :recent, -> { order(created_at: :desc) }

  # Callbacks
  before_update :set_completed_at, if: :completed?

  # Class methods
  def self.dashboard_statistics(user = nil)
    scope = user ? where("creator_id = ? OR assignee_id = ?", user.id, user.id) : all

    # Rails group().count already returns string keys for enums, just symbolize them
    status_counts = scope.group(:status).count.transform_keys(&:to_sym)
    priority_counts = scope.group(:priority).count.transform_keys(&:to_sym)

    {
      total: scope.count,
      by_status: status_counts,
      by_priority: priority_counts,
      overdue_count: scope.overdue.count,
      completed_this_week: scope.completed_between(1.week.ago, Time.current).count,
      assigned_to_me: user ? scope.where(assignee: user).count : 0,
      created_by_me: user ? scope.where(creator: user).count : 0
    }
  end

  # Instance methods
  def overdue?
    due_date.present? && due_date < Time.current && !completed?
  end

  def assigned?
    assignee.present?
  end

  def complete!
    update(status: :completed, completed_at: Time.current)
  end

  def assign_to(user)
    update(assignee: user)
  end

  private

  def set_completed_at
    self.completed_at = Time.current if completed_at.nil?
  end
end
