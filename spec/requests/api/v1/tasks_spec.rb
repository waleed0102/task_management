require 'rails_helper'

RSpec.describe 'Api::V1::Tasks', type: :request do
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:member) { create(:user, :member) }
  let(:other_member) { create(:user, :member) }

  def auth_headers(user)
    token = user.authentication_token || user.generate_authentication_token!
    { 'Authorization' => "Bearer #{token}" }
  end

  describe 'GET /api/v1/tasks' do
    let!(:tasks) { create_list(:task, 3, creator: member) }

    context 'as admin' do
      it 'returns all tasks' do
        get '/api/v1/tasks', headers: auth_headers(admin)
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['data']).to be_an(Array)
      end
    end

    context 'as member' do
      it 'returns only accessible tasks' do
        get '/api/v1/tasks', headers: auth_headers(member)
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
      end
    end

    context 'without authentication' do
      it 'returns unauthorized' do
        get '/api/v1/tasks'
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'GET /api/v1/tasks/:id' do
    let(:task) { create(:task, creator: member) }

    context 'as creator' do
      it 'returns the task' do
        get "/api/v1/tasks/#{task.id}", headers: auth_headers(member)
        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['data']['attributes']['title']).to eq(task.title)
      end
    end

    context 'as unauthorized member' do
      it 'returns forbidden' do
        get "/api/v1/tasks/#{task.id}", headers: auth_headers(other_member)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'POST /api/v1/tasks' do
    let(:valid_params) do
      {
        task: {
          title: 'New Task',
          description: 'Task description',
          priority: 'high',
          due_date: 1.week.from_now
        }
      }
    end

    context 'with valid params' do
      it 'creates a new task' do
        expect {
          post '/api/v1/tasks', params: valid_params, headers: auth_headers(member)
        }.to change(Task, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
      end
    end

    context 'with invalid params' do
      it 'returns error' do
        post '/api/v1/tasks', params: { task: { title: '' } }, headers: auth_headers(member)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe 'PUT /api/v1/tasks/:id' do
    let(:task) { create(:task, creator: member) }

    context 'as creator' do
      it 'updates the task' do
        put "/api/v1/tasks/#{task.id}", params: { task: { title: 'Updated Title' } }, headers: auth_headers(member)
        expect(response).to have_http_status(:ok)
        expect(task.reload.title).to eq('Updated Title')
      end
    end

    context 'as unauthorized member' do
      it 'returns forbidden' do
        put "/api/v1/tasks/#{task.id}", params: { task: { title: 'Updated Title' } }, headers: auth_headers(other_member)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'DELETE /api/v1/tasks/:id' do
    let!(:task) { create(:task, creator: member) }

    context 'as admin' do
      it 'deletes the task' do
        expect {
          delete "/api/v1/tasks/#{task.id}", headers: auth_headers(admin)
        }.to change(Task, :count).by(-1)

        expect(response).to have_http_status(:ok)
      end
    end

    context 'as member' do
      it 'returns forbidden' do
        delete "/api/v1/tasks/#{task.id}", headers: auth_headers(member)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'POST /api/v1/tasks/:id/assign' do
    let(:task) { create(:task, creator: member) }
    let(:assignee) { create(:user) }

    context 'as manager' do
      it 'assigns the task' do
        post "/api/v1/tasks/#{task.id}/assign", params: { assignee_id: assignee.id }, headers: auth_headers(manager)
        expect(response).to have_http_status(:ok)
        expect(task.reload.assignee).to eq(assignee)
      end
    end

    context 'as member' do
      it 'returns forbidden' do
        post "/api/v1/tasks/#{task.id}/assign", params: { assignee_id: assignee.id }, headers: auth_headers(member)
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'POST /api/v1/tasks/:id/complete' do
    let(:task) { create(:task, creator: member) }

    context 'as creator' do
      it 'completes the task' do
        post "/api/v1/tasks/#{task.id}/complete", headers: auth_headers(member)
        expect(response).to have_http_status(:ok)
        expect(task.reload.completed?).to be true
      end
    end
  end

  describe 'GET /api/v1/tasks/dashboard' do
    before do
      create_list(:task, 3, creator: admin)
    end

    it 'returns dashboard statistics' do
      get '/api/v1/tasks/dashboard', headers: auth_headers(admin)
      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response['success']).to be true
      expect(json_response['data']).to have_key('total')
    end
  end

  describe 'GET /api/v1/tasks/overdue' do
    before do
      create_list(:task, 2, :overdue, creator: admin)
    end

    it 'returns overdue tasks' do
      get '/api/v1/tasks/overdue', headers: auth_headers(admin)
      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response['success']).to be true
    end
  end
end
