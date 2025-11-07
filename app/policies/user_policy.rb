class UserPolicy < ApplicationPolicy
  # Scope for filtering users based on role
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        # Admins can see all users
        scope.all
      else
        # Regular users can only see themselves
        scope.where(id: user.id)
      end
    end
  end

  def index?
    # Only admins can list all users
    user.admin?
  end

  def show?
    # Users can view their own profile
    # Admins can view any profile
    user.admin? || record == user
  end

  def create?
    # Only admins can create users
    user.admin?
  end

  def update?
    # Users can update their own profile
    # Admins can update any profile
    user.admin? || record == user
  end

  def destroy?
    # Only admins can delete users
    # Can't delete yourself
    user.admin? && record != user
  end

  def change_role?
    # Only admins can change user roles
    user.admin? && record != user
  end
end
