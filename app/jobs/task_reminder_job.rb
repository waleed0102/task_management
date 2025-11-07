class TaskReminderJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 10.seconds, attempts: 2

  def perform
    # Find all overdue tasks that are not completed
    overdue_tasks = Task.overdue.includes(:creator, :assignee)

    Rails.logger.info "Processing #{overdue_tasks.count} overdue tasks"

    overdue_tasks.find_each(batch_size: 100) do |task|
      begin
        TaskNotificationJob.perform_later(task.id, "overdue")
      rescue StandardError => e
        Rails.logger.error "Failed to enqueue notification for task #{task.id}: #{e.message}"
      end
    end

    # Find tasks due in the next 24 hours
    upcoming_tasks = Task.upcoming(1)
                        .where.not(status: [ :completed, :archived ])
                        .includes(:creator, :assignee)

    Rails.logger.info "Processing #{upcoming_tasks.count} upcoming tasks"

    upcoming_tasks.find_each(batch_size: 100) do |task|
      begin
        send_upcoming_reminder(task)
      rescue StandardError => e
        Rails.logger.error "Failed to send upcoming reminder for task #{task.id}: #{e.message}"
      end
    end
  end

  private

  def send_upcoming_reminder(task)
    recipients = [ task.creator, task.assignee ].compact.uniq

    recipients.each do |recipient|
      # TaskMailer.upcoming_reminder(task, recipient).deliver_later
      Rails.logger.info "Reminder: Task '#{task.title}' is due soon - notifying #{recipient.email}"
    end
  end
end
