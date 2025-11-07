require 'rails_helper'

RSpec.describe TaskAssignmentService do
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:member) { create(:user, :member) }
  let(:assignee) { create(:user) }
  let(:task) { create(:task, creator: member) }

  describe '#call' do
    context 'with valid assignment by admin' do
      it 'assigns the task successfully' do
        service = TaskAssignmentService.new(task, assignee, admin)

        expect {
          service.call
        }.to change { task.reload.assignee }.from(nil).to(assignee)

        expect(service.success?).to be true
        expect(service.errors).to be_empty
      end

      it 'enqueues notification job' do
        service = TaskAssignmentService.new(task, assignee, admin)

        expect {
          service.call
        }.to have_enqueued_job(TaskNotificationJob)
          .with(task.id, 'assigned')
      end
    end

    context 'with valid assignment by manager' do
      it 'assigns the task successfully' do
        service = TaskAssignmentService.new(task, assignee, manager)
        service.call

        expect(service.success?).to be true
        expect(task.reload.assignee).to eq(assignee)
      end
    end

    context 'with invalid assignee' do
      it 'returns false and adds error' do
        service = TaskAssignmentService.new(task, nil, admin)
        service.call

        expect(service.success?).to be false
        expect(service.errors).to include('Invalid assignee')
      end
    end

    context 'when member tries to assign' do
      it 'returns false and adds authorization error' do
        service = TaskAssignmentService.new(task, assignee, member)
        service.call

        expect(service.success?).to be false
        expect(service.errors).to include('You are not authorized to assign tasks')
      end
    end

    context 'when task update fails' do
      it 'returns false and collects errors' do
        task.errors.add(:base, 'Assignee cannot be changed')
        allow_any_instance_of(Task).to receive(:update).and_return(false)

        service = TaskAssignmentService.new(task, assignee, admin)
        service.call

        expect(service.success?).to be false
        expect(service.errors).not_to be_empty
      end
    end

    context 'when an exception occurs' do
      it 'handles exceptions gracefully' do
        allow_any_instance_of(Task).to receive(:update).and_raise(StandardError.new('Database error'))
        service = TaskAssignmentService.new(task, assignee, admin)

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
      service = TaskAssignmentService.new(task, assignee, admin)
      service.call

      result = service.result
      expect(result).to have_key(:success)
      expect(result).to have_key(:task)
      expect(result).to have_key(:errors)
      expect(result[:success]).to be true
    end
  end
end
