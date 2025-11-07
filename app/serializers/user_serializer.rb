class UserSerializer
  include JSONAPI::Serializer

  attributes :id, :email, :first_name, :last_name, :role, :created_at

  attribute :full_name do |user|
    user.full_name
  end

  has_many :created_tasks, serializer: :task
  has_many :assigned_tasks, serializer: :task
end
