class CommentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def resolve
      # Users can see comments on tasks they have access to
      if user.admin? || user.manager?
        scope.all
      else
        # Members can see comments on tasks they created or are assigned to
        scope.joins(:task).where("tasks.creator_id = ? OR tasks.assignee_id = ?", user.id, user.id)
      end
    end
  end

  def index?
    # Users can view comments on tasks they have access to
    TaskPolicy.new(user, record.task).show?
  end

  def show?
    # Users can view a comment if they can view the task
    TaskPolicy.new(user, record.task).show?
  end

  def create?
    # Users can create comments on tasks they have access to
    TaskPolicy.new(user, record.task).show?
  end

  def update?
    # Users can only update their own comments
    record.user == user
  end

  def destroy?
    # Users can delete their own comments
    # Admins can delete any comment
    user.admin? || record.user == user
  end
end
