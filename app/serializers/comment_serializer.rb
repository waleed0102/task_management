class CommentSerializer
  include JSONAPI::Serializer

  attributes :id, :content, :created_at, :updated_at

  belongs_to :task, serializer: :task
  belongs_to :user, serializer: :user

  attribute :user_name do |comment|
    comment.user&.full_name
  end
end
