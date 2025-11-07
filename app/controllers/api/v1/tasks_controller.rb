module Api
  module V1
    class TasksController < BaseController
      before_action :set_task, only: [ :show, :update, :destroy, :assign, :complete, :export ]

      def index
        @tasks = policy_scope(Task)
                  .includes(:creator, :assignee, :comments)
                  .page(params[:page])
                  .per(params[:per_page] || 25)

        # Apply filters
        @tasks = @tasks.by_status(params[:status]) if params[:status].present?
        @tasks = @tasks.by_priority(params[:priority]) if params[:priority].present?
        @tasks = @tasks.assigned_to(User.find(params[:assignee_id])) if params[:assignee_id].present?
        @tasks = @tasks.created_by(User.find(params[:creator_id])) if params[:creator_id].present?
        @tasks = @tasks.overdue if params[:overdue] == "true"
        @tasks = @tasks.upcoming(params[:upcoming_days] || 7) if params[:upcoming] == "true"

        render_success(
          TaskSerializer.new(@tasks, { include: [ :creator, :assignee ] }).serializable_hash[:data],
          meta: pagination_meta(@tasks)
        )
      end

      def show
        authorize @task
        render_success(
          TaskSerializer.new(@task, { include: [ :creator, :assignee, :comments ] }).serializable_hash[:data]
        )
      end

      def create
        authorize Task
        service = TaskCreationService.new(current_user, task_params)

        if service.call
          render_success(
            TaskSerializer.new(service.task).serializable_hash[:data],
            status: :created
          )
        else
          render_error("Failed to create task", errors: service.errors)
        end
      end

      def update
        authorize @task

        if @task.update(task_params)
          render_success(
            TaskSerializer.new(@task).serializable_hash[:data]
          )
        else
          render_error("Failed to update task", errors: @task.errors.full_messages)
        end
      end

      def destroy
        authorize @task

        if @task.destroy
          render_success({ message: "Task deleted successfully" })
        else
          render_error("Failed to delete task")
        end
      end

      def assign
        authorize @task, :assign?

        assignee = User.find(params[:assignee_id])
        service = TaskAssignmentService.new(@task, assignee, current_user)

        if service.call
          render_success(
            TaskSerializer.new(service.task).serializable_hash[:data]
          )
        else
          render_error("Failed to assign task", errors: service.errors)
        end
      end

      def complete
        authorize @task, :complete?

        service = TaskCompletionService.new(@task, current_user)

        if service.call
          render_success(
            TaskSerializer.new(service.task).serializable_hash[:data]
          )
        else
          render_error("Failed to complete task", errors: service.errors)
        end
      end

      def dashboard
        authorize Task, :dashboard?

        stats = Task.dashboard_statistics(current_user)

        render_success(stats)
      end

      def overdue
        authorize Task, :overdue?

        @tasks = policy_scope(Task)
                  .overdue
                  .includes(:creator, :assignee)
                  .page(params[:page])
                  .per(params[:per_page] || 25)

        render_success(
          TaskSerializer.new(@tasks, { include: [ :creator, :assignee ] }).serializable_hash[:data],
          meta: pagination_meta(@tasks)
        )
      end

      def export
        authorize @task, :export?

        # In a real application, this would generate a CSV or PDF
        render_success({
          task: TaskSerializer.new(@task, { include: [ :creator, :assignee, :comments ] }).serializable_hash[:data],
          format: "json"
        })
      end

      private

      def set_task
        @task = Task.find(params[:id])
      end

      def task_params
        params.require(:task).permit(
          :title,
          :description,
          :status,
          :priority,
          :due_date,
          :assignee_id
        )
      end
    end
  end
end
