require 'rails_helper'

RSpec.describe Task, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_length_of(:title).is_at_most(255) }
    it { should validate_presence_of(:status) }
    it { should validate_presence_of(:priority) }
    it { should validate_presence_of(:creator) }
  end

  describe 'associations' do
    it { should belong_to(:creator).class_name('User') }
    it { should belong_to(:assignee).class_name('User').optional }
    it { should have_many(:comments).dependent(:destroy) }
  end

  describe 'enums' do
    it { should define_enum_for(:status).with_values(pending: 0, in_progress: 1, completed: 2, archived: 3) }
    it { should define_enum_for(:priority).with_values(low: 0, medium: 1, high: 2, urgent: 3) }
  end

  describe 'scopes' do
    let!(:user) { create(:user) }
    let!(:pending_task) { create(:task, :pending, creator: user) }
    let!(:completed_task) { create(:task, :completed, creator: user) }
    let!(:overdue_task) { create(:task, :overdue, creator: user) }
    let!(:upcoming_task) { create(:task, :upcoming, creator: user) }
    let!(:high_priority_task) { create(:task, :high_priority, creator: user) }

    describe '.by_status' do
      it 'returns tasks with specified status' do
        expect(Task.by_status(:pending)).to include(pending_task)
        expect(Task.by_status(:pending)).not_to include(completed_task)
      end
    end

    describe '.by_priority' do
      it 'returns tasks with specified priority' do
        expect(Task.by_priority(:high)).to include(high_priority_task)
      end
    end

    describe '.overdue' do
      it 'returns overdue tasks that are not completed' do
        expect(Task.overdue).to include(overdue_task)
        expect(Task.overdue).not_to include(completed_task)
      end
    end

    describe '.upcoming' do
      it 'returns tasks due within specified days' do
        expect(Task.upcoming(7)).to include(upcoming_task)
      end
    end

    describe '.completed_between' do
      it 'returns completed tasks within date range' do
        expect(Task.completed_between(2.days.ago, Time.current)).to include(completed_task)
      end
    end

    describe '.assigned_to' do
      let!(:assignee) { create(:user) }
      let!(:assigned_task) { create(:task, :with_assignee, assignee: assignee, creator: user) }

      it 'returns tasks assigned to user' do
        expect(Task.assigned_to(assignee)).to include(assigned_task)
      end
    end

    describe '.unassigned' do
      it 'returns tasks without assignee' do
        expect(Task.unassigned).to include(pending_task)
      end
    end
  end

  describe '#overdue?' do
    context 'when task is past due date and not completed' do
      let(:task) { build(:task, :overdue) }

      it 'returns true' do
        expect(task.overdue?).to be true
      end
    end

    context 'when task is completed' do
      let(:task) { build(:task, status: :completed, due_date: 5.days.ago) }

      it 'returns false' do
        expect(task.overdue?).to be false
      end
    end

    context 'when task has no due date' do
      let(:task) { build(:task, due_date: nil) }

      it 'returns false' do
        expect(task.overdue?).to be false
      end
    end
  end

  describe '#assigned?' do
    context 'when task has assignee' do
      let(:task) { build(:task, :with_assignee) }

      it 'returns true' do
        expect(task.assigned?).to be true
      end
    end

    context 'when task has no assignee' do
      let(:task) { build(:task) }

      it 'returns false' do
        expect(task.assigned?).to be false
      end
    end
  end

  describe '#complete!' do
    let(:task) { create(:task, :pending) }

    it 'marks task as completed' do
      task.complete!
      expect(task.reload.completed?).to be true
      expect(task.completed_at).to be_present
    end
  end

  describe '.dashboard_statistics' do
    let(:user) { create(:user) }
    before do
      create_list(:task, 3, :pending, creator: user, due_date: 7.days.from_now)
      create_list(:task, 2, :completed, creator: user)
      create(:task, :overdue, creator: user) # This is also pending status
    end

    it 'returns correct statistics' do
      stats = Task.dashboard_statistics(user)

      expect(stats[:total]).to eq(6)
      # The overdue task is also pending, so we have 4 pending total
      expect(stats[:by_status][:pending]).to eq(4)
      expect(stats[:by_status][:completed]).to eq(2)
      expect(stats[:overdue_count]).to eq(1)
    end
  end

  describe 'callbacks' do
    describe 'set_completed_at' do
      let(:task) { create(:task, :pending) }

      it 'sets completed_at when status changes to completed' do
        task.update(status: :completed)
        expect(task.completed_at).to be_present
      end

      it 'does not change completed_at if already set' do
        original_time = 2.days.ago
        task.update(status: :completed, completed_at: original_time)
        task.update(description: 'Updated')

        expect(task.completed_at.to_i).to eq(original_time.to_i)
      end
    end
  end
end
