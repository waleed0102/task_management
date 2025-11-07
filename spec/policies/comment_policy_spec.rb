require 'rails_helper'

RSpec.describe CommentPolicy, type: :policy do
  subject { described_class }

  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:member) { create(:user, :member) }
  let(:other_member) { create(:user, :member) }
  let(:task) { create(:task, creator: member) }
  let(:comment) { create(:comment, task: task, user: member) }

  permissions :index?, :show?, :create? do
    it 'grants access if user can view the task' do
      expect(subject).to permit(member, comment)
      expect(subject).to permit(admin, comment)
      expect(subject).to permit(manager, comment)
    end

    it 'denies access if user cannot view the task' do
      other_task = create(:task, creator: other_member)
      other_comment = create(:comment, task: other_task)
      expect(subject).not_to permit(member, other_comment)
    end
  end

  permissions :update? do
    it 'grants access to comment owner' do
      expect(subject).to permit(member, comment)
    end

    it 'denies access to other users' do
      expect(subject).not_to permit(other_member, comment)
      expect(subject).not_to permit(admin, comment)
    end
  end

  permissions :destroy? do
    it 'grants access to comment owner' do
      expect(subject).to permit(member, comment)
    end

    it 'grants access to admin' do
      expect(subject).to permit(admin, comment)
    end

    it 'denies access to other users' do
      expect(subject).not_to permit(other_member, comment)
      expect(subject).not_to permit(manager, comment)
    end
  end

  describe 'Scope' do
    let!(:accessible_task) { create(:task, creator: member, assignee: other_member) }
    let!(:inaccessible_task) { create(:task, creator: admin) }
    let!(:accessible_comment) { create(:comment, task: accessible_task) }
    let!(:inaccessible_comment) { create(:comment, task: inaccessible_task) }

    context 'for admin' do
      it 'returns all comments' do
        scope = Pundit.policy_scope(admin, Comment)
        expect(scope).to include(accessible_comment, inaccessible_comment)
      end
    end

    context 'for manager' do
      it 'returns all comments' do
        scope = Pundit.policy_scope(manager, Comment)
        expect(scope).to include(accessible_comment, inaccessible_comment)
      end
    end

    context 'for member' do
      it 'returns only comments on accessible tasks' do
        scope = Pundit.policy_scope(member, Comment)
        expect(scope).to include(accessible_comment)
        expect(scope).not_to include(inaccessible_comment)
      end
    end
  end
end
