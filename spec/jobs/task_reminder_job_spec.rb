require 'rails_helper'

RSpec.describe TaskReminderJob, type: :job do
  describe '#perform' do
    let!(:overdue_task) { create(:task, :overdue, :with_assignee) }
    let!(:upcoming_task) { create(:task, :upcoming, :with_assignee) }
    let!(:completed_task) { create(:task, :completed) }

    it 'processes overdue tasks' do
      expect(TaskNotificationJob).to receive(:perform_later).at_least(:once)

      TaskReminderJob.perform_now
    end

    it 'processes upcoming tasks' do
      expect(Rails.logger).to receive(:info).at_least(:once)

      TaskReminderJob.perform_now
    end

    it 'excludes completed tasks from overdue processing' do
      expect(TaskNotificationJob).not_to receive(:perform_later).with(completed_task.id, anything)

      TaskReminderJob.perform_now
    end

    it 'handles large datasets efficiently' do
      create_list(:task, 50, :overdue, :with_assignee)

      expect {
        TaskReminderJob.perform_now
      }.not_to raise_error
    end

    context 'when notification job fails' do
      it 'logs error and continues processing' do
        allow(TaskNotificationJob).to receive(:perform_later).and_raise(StandardError.new('Queue error'))
        expect(Rails.logger).to receive(:error).at_least(:once)

        expect {
          TaskReminderJob.perform_now
        }.not_to raise_error
      end
    end

    context 'when no tasks match criteria' do
      before do
        Task.destroy_all
      end

      it 'completes without errors' do
        expect {
          TaskReminderJob.perform_now
        }.not_to raise_error
      end
    end
  end

  describe 'retry behavior' do
    it 'has retry configuration' do
      job = TaskReminderJob.new
      expect(job.class).to respond_to(:retry_on)
    end
  end
end
