require 'rails_helper'

RSpec.describe TaskPolicy, type: :policy do
  subject { described_class }

  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:member) { create(:user, :member) }
  let(:other_member) { create(:user, :member) }
  let(:task) { create(:task, creator: member) }

  permissions :index?, :dashboard?, :overdue? do
    it 'grants access to all authenticated users' do
      expect(subject).to permit(admin, Task)
      expect(subject).to permit(manager, Task)
      expect(subject).to permit(member, Task)
    end
  end

  permissions :show? do
    it 'grants access to admin' do
      expect(subject).to permit(admin, task)
    end

    it 'grants access to manager' do
      expect(subject).to permit(manager, task)
    end

    it 'grants access to creator' do
      expect(subject).to permit(member, task)
    end

    it 'denies access to other members' do
      expect(subject).not_to permit(other_member, task)
    end

    context 'when member is assignee' do
      before { task.update(assignee: other_member) }

      it 'grants access' do
        expect(subject).to permit(other_member, task)
      end
    end
  end

  permissions :create? do
    it 'grants access to all authenticated users' do
      expect(subject).to permit(admin, Task)
      expect(subject).to permit(manager, Task)
      expect(subject).to permit(member, Task)
    end
  end

  permissions :update? do
    it 'grants access to admin' do
      expect(subject).to permit(admin, task)
    end

    it 'grants access to manager' do
      expect(subject).to permit(manager, task)
    end

    it 'grants access to creator' do
      expect(subject).to permit(member, task)
    end

    it 'denies access to other members' do
      expect(subject).not_to permit(other_member, task)
    end
  end

  permissions :destroy? do
    it 'grants access only to admin' do
      expect(subject).to permit(admin, task)
      expect(subject).not_to permit(manager, task)
      expect(subject).not_to permit(member, task)
    end
  end

  permissions :assign? do
    it 'grants access to admin and manager' do
      expect(subject).to permit(admin, task)
      expect(subject).to permit(manager, task)
    end

    it 'denies access to members' do
      expect(subject).not_to permit(member, task)
    end
  end

  permissions :complete? do
    it 'grants access to admin and manager' do
      expect(subject).to permit(admin, task)
      expect(subject).to permit(manager, task)
    end

    it 'grants access to creator' do
      expect(subject).to permit(member, task)
    end

    context 'when member is assignee' do
      before { task.update(assignee: other_member) }

      it 'grants access' do
        expect(subject).to permit(other_member, task)
      end
    end
  end

  describe 'Scope' do
    let!(:admin_task) { create(:task, creator: admin) }
    let!(:member_task) { create(:task, creator: member) }
    let!(:assigned_task) { create(:task, creator: admin, assignee: member) }

    context 'for admin' do
      it 'returns all tasks' do
        scope = Pundit.policy_scope(admin, Task)
        expect(scope).to include(admin_task, member_task, assigned_task)
      end
    end

    context 'for manager' do
      it 'returns all tasks' do
        scope = Pundit.policy_scope(manager, Task)
        expect(scope).to include(admin_task, member_task, assigned_task)
      end
    end

    context 'for member' do
      it 'returns only their created or assigned tasks' do
        scope = Pundit.policy_scope(member, Task)
        expect(scope).to include(member_task, assigned_task)
        expect(scope).not_to include(admin_task)
      end
    end
  end
end
