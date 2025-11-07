module Api
  module V1
    class CommentsController < BaseController
      before_action :set_task
      before_action :set_comment, only: [ :destroy ]

      def index
        authorize @task, :show? # Check if user can view the task

        @comments = @task.comments
                         .includes(:user)
                         .recent
                         .page(params[:page])
                         .per(params[:per_page] || 25)

        render_success(
          CommentSerializer.new(@comments, { include: [ :user ] }).serializable_hash[:data],
          meta: pagination_meta(@comments)
        )
      end

      def create
        @comment = @task.comments.build(comment_params)
        @comment.user = current_user

        authorize @comment

        if @comment.save
          render_success(
            CommentSerializer.new(@comment).serializable_hash[:data],
            status: :created
          )
        else
          render_error("Failed to create comment", errors: @comment.errors.full_messages)
        end
      end

      def destroy
        authorize @comment

        if @comment.destroy
          render_success({ message: "Comment deleted successfully" })
        else
          render_error("Failed to delete comment")
        end
      end

      private

      def set_task
        @task = Task.find(params[:task_id])
      end

      def set_comment
        @comment = @task.comments.find(params[:id])
      end

      def comment_params
        params.require(:comment).permit(:content)
      end
    end
  end
end
