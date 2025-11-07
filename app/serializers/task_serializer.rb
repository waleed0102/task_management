class TaskSerializer
  include JSONAPI::Serializer

  attributes :id, :title, :description, :status, :priority, :due_date, :completed_at, :created_at, :updated_at

  attribute :is_overdue do |task|
    task.overdue?
  end

  attribute :is_assigned do |task|
    task.assigned?
  end

  belongs_to :creator, serializer: :user
  belongs_to :assignee, serializer: :user
  has_many :comments, serializer: :comment

  # Include creator info
  attribute :creator_name do |task|
    task.creator&.full_name
  end

  # Include assignee info
  attribute :assignee_name do |task|
    task.assignee&.full_name
  end
end
