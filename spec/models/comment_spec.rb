require 'rails_helper'

RSpec.describe Comment, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:content) }
    it { should validate_length_of(:content).is_at_least(1).is_at_most(5000) }
    it { should validate_presence_of(:task) }
    it { should validate_presence_of(:user) }
  end

  describe 'associations' do
    it { should belong_to(:task) }
    it { should belong_to(:user) }
  end

  describe 'scopes' do
    let(:task) { create(:task) }
    let(:user) { create(:user) }
    let!(:old_comment) { create(:comment, task: task, user: user, created_at: 2.days.ago) }
    let!(:new_comment) { create(:comment, task: task, user: user, created_at: 1.hour.ago) }

    describe '.recent' do
      it 'returns comments ordered by created_at desc' do
        expect(Comment.recent.first).to eq(new_comment)
        expect(Comment.recent.last).to eq(old_comment)
      end
    end

    describe '.for_task' do
      it 'returns comments for a specific task' do
        other_task = create(:task)
        other_comment = create(:comment, task: other_task)

        expect(Comment.for_task(task)).to include(old_comment, new_comment)
        expect(Comment.for_task(task)).not_to include(other_comment)
      end
    end

    describe '.by_user' do
      it 'returns comments by a specific user' do
        other_user = create(:user)
        other_comment = create(:comment, user: other_user)

        expect(Comment.by_user(user)).to include(old_comment, new_comment)
        expect(Comment.by_user(user)).not_to include(other_comment)
      end
    end
  end
end
