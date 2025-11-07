class TaskNotificationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(task_id, notification_type)
    task = Task.find_by(id: task_id)
    unless task
      Rails.logger.error "Task not found: Task with id #{task_id} does not exist"
      return
    end

    case notification_type
    when "assigned"
      send_assignment_notification(task)
    when "completed"
      send_completion_notification(task)
    when "overdue"
      send_overdue_notification(task)
    end
  rescue ActiveRecord::RecordNotFound => e
    Rails.logger.error "Task not found: #{e.message}"
  rescue StandardError => e
    Rails.logger.error "TaskNotificationJob failed: #{e.message}"
    raise
  end

  private

  def send_assignment_notification(task)
    return unless task.assignee

    # In a real application, this would send an email
    # TaskMailer.assignment_notification(task).deliver_later
    Rails.logger.info "Notification: Task '#{task.title}' assigned to #{task.assignee.email}"
  end

  def send_completion_notification(task)
    # Notify the creator that their task has been completed
    return unless task.creator

    # TaskMailer.completion_notification(task).deliver_later
    Rails.logger.info "Notification: Task '#{task.title}' has been completed"
  end

  def send_overdue_notification(task)
    # Notify assignee and creator about overdue task
    recipients = [ task.creator, task.assignee ].compact.uniq

    recipients.each do |recipient|
      # TaskMailer.overdue_notification(task, recipient).deliver_later
      Rails.logger.info "Notification: Task '#{task.title}' is overdue - notifying #{recipient.email}"
    end
  end
end
