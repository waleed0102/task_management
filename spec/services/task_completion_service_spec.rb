require 'rails_helper'

RSpec.describe TaskCompletionService do
  let(:user) { create(:user) }
  let(:task) { create(:task, creator: user, status: :pending) }

  describe '#call' do
    context 'with valid task' do
      it 'completes the task successfully' do
        service = TaskCompletionService.new(task, user)

        expect {
          service.call
        }.to change { task.reload.status }.from('pending').to('completed')

        expect(service.success?).to be true
        expect(task.completed?).to be true
        expect(task.completed_at).to be_present
        expect(service.errors).to be_empty
      end

      it 'sets completed_at timestamp' do
        service = TaskCompletionService.new(task, user)
        service.call

        expect(task.reload.completed_at).to be_within(1.second).of(Time.current)
      end

      it 'enqueues notification job' do
        service = TaskCompletionService.new(task, user)

        expect {
          service.call
        }.to have_enqueued_job(TaskNotificationJob)
          .with(task.id, 'completed')
      end
    end

    context 'when task update fails' do
      it 'returns false and collects errors' do
        task.errors.add(:base, 'Status cannot be changed')
        allow_any_instance_of(Task).to receive(:update).and_return(false)

        service = TaskCompletionService.new(task, user)
        service.call

        expect(service.success?).to be false
        expect(service.errors).not_to be_empty
      end
    end

    context 'when an exception occurs' do
      it 'handles exceptions gracefully' do
        allow_any_instance_of(Task).to receive(:update).and_raise(StandardError.new('Database error'))
        service = TaskCompletionService.new(task, user)

        expect {
          service.call
        }.not_to raise_error

        expect(service.success?).to be false
        expect(service.errors).to include('Database error')
      end
    end
  end

  describe '#result' do
    it 'returns a hash with success, task, and errors' do
      service = TaskCompletionService.new(task, user)
      service.call

      result = service.result
      expect(result).to have_key(:success)
      expect(result).to have_key(:task)
      expect(result).to have_key(:errors)
      expect(result[:success]).to be true
    end
  end
end
