class TaskCompletionService
  attr_reader :task, :errors

  def initialize(task, user)
    @task = task
    @user = user
    @errors = []
  end

  def call
    begin
      ActiveRecord::Base.transaction do
        unless @task.update(status: :completed, completed_at: Time.current)
          @errors = @task.errors.full_messages
          raise ActiveRecord::Rollback
        end

        # Enqueue notification job
        TaskNotificationJob.perform_later(@task.id, "completed")
      end

      success?
    rescue StandardError => e
      @errors << e.message
      false
    end
  end

  def success?
    @errors.empty? && @task.completed?
  end

  def result
    {
      success: success?,
      task: @task,
      errors: @errors
    }
  end
end
