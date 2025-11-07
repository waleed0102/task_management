class TaskPolicy < ApplicationPolicy
  # Scope for filtering tasks based on user role
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin? || user.manager?
        # Admins and managers can see all tasks
        scope.all
      else
        # Members can only see tasks they created or are assigned to
        scope.where("creator_id = ? OR assignee_id = ?", user.id, user.id)
      end
    end
  end

  # Anyone can view tasks they have access to (via Scope)
  def index?
    true
  end

  def show?
    user.admin? || user.manager? || record.creator == user || record.assignee == user
  end

  def create?
    # All authenticated users can create tasks
    true
  end

  def update?
    # Admins and managers can edit any task
    # Members can only edit their own tasks
    user.admin? || user.manager? || record.creator == user
  end

  def destroy?
    # Only admins can delete tasks
    user.admin?
  end

  def assign?
    # Admins and managers can assign tasks
    user.admin? || user.manager?
  end

  def complete?
    # Users can complete tasks they created or are assigned to
    # Admins and managers can complete any task
    user.admin? || user.manager? || record.creator == user || record.assignee == user
  end

  def dashboard?
    # All authenticated users can view dashboard
    true
  end

  def overdue?
    # All authenticated users can view overdue tasks
    true
  end

  def export?
    # All users can export their own tasks
    # Admins and managers can export any task
    user.admin? || user.manager? || record.creator == user || record.assignee == user
  end
end
