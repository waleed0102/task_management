class TaskCreationService
  attr_reader :task, :errors

  def initialize(user, params)
    @user = user
    @params = params
    @errors = []
  end

  def call
    begin
      ActiveRecord::Base.transaction do
        @task = Task.new(@params)
        @task.creator = @user

        unless @task.save
          @errors = @task.errors.full_messages
          raise ActiveRecord::Rollback
        end

        # Enqueue notification job if task is assigned
        if @task.assignee.present?
          TaskNotificationJob.perform_later(@task.id, "assigned")
        end
      end

      success?
    rescue StandardError => e
      @errors << e.message
      false
    end
  end

  def success?
    @errors.empty? && @task.present? && @task.persisted?
  end

  def result
    {
      success: success?,
      task: @task,
      errors: @errors
    }
  end
end
