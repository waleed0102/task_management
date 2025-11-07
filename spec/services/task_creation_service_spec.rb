require 'rails_helper'

RSpec.describe TaskCreationService do
  let(:user) { create(:user) }
  let(:assignee) { create(:user) }
  let(:valid_params) do
    {
      title: 'New Task',
      description: 'Task description',
      priority: 'high',
      status: 'pending',
      due_date: 1.week.from_now,
      assignee_id: assignee.id
    }
  end

  describe '#call' do
    context 'with valid params' do
      it 'creates a task successfully' do
        service = TaskCreationService.new(user, valid_params)

        expect {
          service.call
        }.to change(Task, :count).by(1)

        expect(service.success?).to be true
        expect(service.task).to be_persisted
        expect(service.task.creator).to eq(user)
        expect(service.task.title).to eq('New Task')
        expect(service.errors).to be_empty
      end

      it 'sets the creator to the current user' do
        service = TaskCreationService.new(user, valid_params)
        service.call

        expect(service.task.creator).to eq(user)
      end

      it 'enqueues notification job when task is assigned' do
        service = TaskCreationService.new(user, valid_params)
        service.call

        expect(service.success?).to be true
        expect(TaskNotificationJob).to have_been_enqueued.with(service.task.id, 'assigned')
      end

      it 'does not enqueue notification when task is not assigned' do
        params_without_assignee = valid_params.except(:assignee_id)
        service = TaskCreationService.new(user, params_without_assignee)

        expect {
          service.call
        }.not_to have_enqueued_job(TaskNotificationJob)
      end
    end

    context 'with invalid params' do
      it 'returns false and does not create task' do
        invalid_params = { title: '' }
        service = TaskCreationService.new(user, invalid_params)

        expect {
          service.call
        }.not_to change(Task, :count)

        expect(service.success?).to be false
        expect(service.task).not_to be_persisted
        expect(service.errors).not_to be_empty
      end

      it 'collects validation errors' do
        invalid_params = { title: '' }
        service = TaskCreationService.new(user, invalid_params)
        service.call

        expect(service.errors).to include(a_string_matching(/title/i))
      end
    end

    context 'when an exception occurs' do
      it 'handles exceptions gracefully' do
        allow_any_instance_of(Task).to receive(:save).and_raise(StandardError.new('Database error'))
        service = TaskCreationService.new(user, valid_params)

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
      service = TaskCreationService.new(user, valid_params)
      service.call

      result = service.result
      expect(result).to have_key(:success)
      expect(result).to have_key(:task)
      expect(result).to have_key(:errors)
      expect(result[:success]).to be true
    end
  end
end
