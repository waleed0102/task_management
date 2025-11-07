require 'rails_helper'

RSpec.describe 'Api::V1::Comments', type: :request do
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:member) { create(:user, :member) }
  let(:other_member) { create(:user, :member) }
  let(:task) { create(:task, creator: member) }

  def auth_headers(user)
    token = user.authentication_token || user.generate_authentication_token!
    { 'Authorization' => "Bearer #{token}" }
  end

  describe 'GET /api/v1/tasks/:task_id/comments' do
    let!(:comments) { create_list(:comment, 3, task: task) }

    context 'as task creator' do
      it 'returns comments for the task' do
        get "/api/v1/tasks/#{task.id}/comments", headers: auth_headers(member)
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['data']).to be_an(Array)
        expect(json_response['data'].length).to eq(3)
      end
    end

    context 'as admin' do
      it 'returns comments for the task' do
        get "/api/v1/tasks/#{task.id}/comments", headers: auth_headers(admin)
        expect(response).to have_http_status(:ok)
      end
    end

    context 'as unauthorized user' do
      it 'returns forbidden' do
        # Create a task that member has no access to (not creator, not assignee)
        other_task = create(:task, creator: other_member, assignee: nil)
        get "/api/v1/tasks/#{other_task.id}/comments", headers: auth_headers(member)
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'without authentication' do
      it 'returns unauthorized' do
        get "/api/v1/tasks/#{task.id}/comments"
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'POST /api/v1/tasks/:task_id/comments' do
    let(:valid_params) do
      {
        comment: {
          content: 'This is a test comment'
        }
      }
    end

    context 'with valid params' do
      it 'creates a new comment' do
        expect {
          post "/api/v1/tasks/#{task.id}/comments",
               params: valid_params,
               headers: auth_headers(member)
        }.to change(Comment, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['data']['attributes']['content']).to eq('This is a test comment')
      end
    end

    context 'with invalid params' do
      it 'returns error' do
        post "/api/v1/tasks/#{task.id}/comments",
             params: { comment: { content: '' } },
             headers: auth_headers(member)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'as unauthorized user' do
      it 'returns forbidden' do
        other_task = create(:task, creator: other_member)
        post "/api/v1/tasks/#{other_task.id}/comments",
             params: valid_params,
             headers: auth_headers(member)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'DELETE /api/v1/tasks/:task_id/comments/:id' do
    let!(:comment) { create(:comment, task: task, user: member) }

    context 'as comment owner' do
      it 'deletes the comment' do
        expect {
          delete "/api/v1/tasks/#{task.id}/comments/#{comment.id}",
                 headers: auth_headers(member)
        }.to change(Comment, :count).by(-1)

        expect(response).to have_http_status(:ok)
      end
    end

    context 'as admin' do
      it 'deletes any comment' do
        other_comment = create(:comment, task: task, user: member)
        expect {
          delete "/api/v1/tasks/#{task.id}/comments/#{other_comment.id}",
                 headers: auth_headers(admin)
        }.to change(Comment, :count).by(-1)

        expect(response).to have_http_status(:ok)
      end
    end

    context 'as unauthorized user' do
      it 'returns forbidden' do
        other_comment = create(:comment, task: task, user: other_member)
        delete "/api/v1/tasks/#{task.id}/comments/#{other_comment.id}",
               headers: auth_headers(member)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
