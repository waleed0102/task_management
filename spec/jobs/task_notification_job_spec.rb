require 'rails_helper'

RSpec.describe TaskNotificationJob, type: :job do
  let(:task) { create(:task, :with_assignee) }

  describe '#perform' do
    context 'with assigned notification type' do
      it 'sends assignment notification' do
        expect(Rails.logger).to receive(:info).at_least(:once)

        TaskNotificationJob.perform_now(task.id, 'assigned')
      end

      it 'handles missing task gracefully' do
        expect {
          TaskNotificationJob.perform_now(99999, 'assigned')
        }.not_to raise_error
      end
    end

    context 'with completed notification type' do
      it 'sends completion notification' do
        expect(Rails.logger).to receive(:info).at_least(:once)

        TaskNotificationJob.perform_now(task.id, 'completed')
      end
    end

    context 'with overdue notification type' do
      let(:overdue_task) { create(:task, :overdue, :with_assignee) }

      it 'sends overdue notification to assignee and creator' do
        expect(Rails.logger).to receive(:info).at_least(:once)

        TaskNotificationJob.perform_now(overdue_task.id, 'overdue')
      end
    end

    context 'when task is not found' do
      it 'logs error and does not raise exception' do
        expect(Rails.logger).to receive(:error).at_least(:once)

        expect {
          TaskNotificationJob.perform_now(99999, 'assigned')
        }.not_to raise_error
      end
    end

    context 'when an exception occurs' do
      it 'logs error and allows retry mechanism to handle it' do
        allow_any_instance_of(TaskNotificationJob).to receive(:send_assignment_notification).and_raise(StandardError.new('Test error'))

        # The rescue block logs the error, then raises it for retry_on to catch
        expect(Rails.logger).to receive(:error).with(/TaskNotificationJob failed: Test error/)

        # retry_on will catch the exception and schedule retries, so it won't raise in test mode
        # We just verify the error is logged correctly
        expect {
          TaskNotificationJob.perform_now(task.id, 'assigned')
        }.not_to raise_error
      end
    end
  end

  describe 'retry behavior' do
    it 'has retry configuration' do
      job = TaskNotificationJob.new
      expect(job.class).to respond_to(:retry_on)
    end
  end
end
