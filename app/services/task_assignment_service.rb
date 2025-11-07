class TaskAssignmentService
  attr_reader :task, :errors

  def initialize(task, assignee, assigner)
    @task = task
    @assignee = assignee
    @assigner = assigner
    @errors = []
  end

  def call
    begin
      # Validate assignee
      unless @assignee.is_a?(User)
        @errors << "Invalid assignee"
        return false
      end

      # Validate authorization (should be done in controller, but double-check here)
      unless can_assign?
        @errors << "You are not authorized to assign tasks"
        return false
      end

      ActiveRecord::Base.transaction do
        unless @task.update(assignee: @assignee)
          @errors = @task.errors.full_messages
          raise ActiveRecord::Rollback
        end

        # Enqueue notification job
        TaskNotificationJob.perform_later(@task.id, "assigned")
      end

      success?
    rescue StandardError => e
      @errors << e.message
      false
    end
  end

  def success?
    @errors.empty? && @task.assignee == @assignee
  end

  def result
    {
      success: success?,
      task: @task,
      errors: @errors
    }
  end

  private

  def can_assign?
    @assigner.admin? || @assigner.manager?
  end
end
