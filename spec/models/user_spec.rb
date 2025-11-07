require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject { build(:user) }

    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_presence_of(:role) }
    it { should allow_value('test@example.com').for(:email) }
    it { should_not allow_value('invalid_email').for(:email) }
  end

  describe 'associations' do
    it { should have_many(:created_tasks).class_name('Task').with_foreign_key('creator_id') }
    it { should have_many(:assigned_tasks).class_name('Task').with_foreign_key('assignee_id') }
    it { should have_many(:comments) }
  end

  describe 'enums' do
    it { should define_enum_for(:role).with_values(member: 0, manager: 1, admin: 2) }
  end

  describe '#full_name' do
    context 'when first_name and last_name are present' do
      let(:user) { build(:user, first_name: 'John', last_name: 'Doe') }

      it 'returns the full name' do
        expect(user.full_name).to eq('John Doe')
      end
    end

    context 'when only first_name is present' do
      let(:user) { build(:user, first_name: 'John', last_name: nil) }

      it 'returns the first name' do
        expect(user.full_name).to eq('John')
      end
    end

    context 'when names are blank' do
      let(:user) { build(:user, first_name: '', last_name: '', email: 'test@example.com') }

      it 'returns the email' do
        expect(user.full_name).to eq('test@example.com')
      end
    end
  end

  describe 'role methods' do
    let(:admin) { build(:user, :admin) }
    let(:manager) { build(:user, :manager) }
    let(:member) { build(:user, :member) }

    it 'correctly identifies admin' do
      expect(admin.admin?).to be true
      expect(admin.manager?).to be false
      expect(admin.member?).to be false
    end

    it 'correctly identifies manager' do
      expect(manager.admin?).to be false
      expect(manager.manager?).to be true
      expect(manager.member?).to be false
    end

    it 'correctly identifies member' do
      expect(member.admin?).to be false
      expect(member.manager?).to be false
      expect(member.member?).to be true
    end
  end
end
