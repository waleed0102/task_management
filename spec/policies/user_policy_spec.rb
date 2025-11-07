require 'rails_helper'

RSpec.describe UserPolicy, type: :policy do
  subject { described_class }

  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:member) { create(:user, :member) }
  let(:other_member) { create(:user, :member) }

  permissions :index? do
    it 'grants access only to admin' do
      expect(subject).to permit(admin, User)
      expect(subject).not_to permit(manager, User)
      expect(subject).not_to permit(member, User)
    end
  end

  permissions :show? do
    it 'grants access to admin for any user' do
      expect(subject).to permit(admin, member)
    end

    it 'grants access to user for their own profile' do
      expect(subject).to permit(member, member)
    end

    it 'denies access to other users' do
      expect(subject).not_to permit(member, other_member)
    end
  end

  permissions :create? do
    it 'grants access only to admin' do
      expect(subject).to permit(admin, User)
      expect(subject).not_to permit(manager, User)
      expect(subject).not_to permit(member, User)
    end
  end

  permissions :update? do
    it 'grants access to admin for any user' do
      expect(subject).to permit(admin, member)
    end

    it 'grants access to user for their own profile' do
      expect(subject).to permit(member, member)
    end

    it 'denies access to other users' do
      expect(subject).not_to permit(member, other_member)
    end
  end

  permissions :destroy? do
    it 'grants access only to admin' do
      expect(subject).to permit(admin, member)
      expect(subject).not_to permit(manager, member)
      expect(subject).not_to permit(member, member)
    end

    it 'denies access when trying to delete self' do
      expect(subject).not_to permit(admin, admin)
    end
  end

  permissions :change_role? do
    it 'grants access only to admin' do
      expect(subject).to permit(admin, member)
      expect(subject).not_to permit(manager, member)
      expect(subject).not_to permit(member, member)
    end

    it 'denies access when trying to change own role' do
      expect(subject).not_to permit(admin, admin)
    end
  end

  describe 'Scope' do
    let!(:admin_user) { create(:user, :admin) }
    let!(:manager_user) { create(:user, :manager) }
    let!(:member_user) { create(:user, :member) }

    context 'for admin' do
      it 'returns all users' do
        scope = Pundit.policy_scope(admin, User)
        expect(scope).to include(admin_user, manager_user, member_user, admin)
      end
    end

    context 'for manager' do
      it 'returns only themselves' do
        scope = Pundit.policy_scope(manager, User)
        expect(scope).to include(manager)
        expect(scope).not_to include(admin_user, member_user)
      end
    end

    context 'for member' do
      it 'returns only themselves' do
        scope = Pundit.policy_scope(member, User)
        expect(scope).to include(member)
        expect(scope).not_to include(admin_user, manager_user)
      end
    end
  end
end
