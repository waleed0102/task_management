# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

require 'faker'

puts "Seeding database..."

# Clear existing data
Comment.destroy_all
Task.destroy_all
User.destroy_all

puts "Creating users..."

# Create users with different roles
admin = User.create!(
  email: 'admin@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Admin',
  last_name: 'User',
  role: :admin
)

manager = User.create!(
  email: 'manager@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Manager',
  last_name: 'User',
  role: :manager
)

member = User.create!(
  email: 'member@example.com',
  password: 'password123',
  password_confirmation: 'password123',
  first_name: 'Member',
  last_name: 'User',
  role: :member
)

# Create additional users
additional_users = []
5.times do
  user = User.create!(
    email: Faker::Internet.unique.email,
    password: 'password123',
    password_confirmation: 'password123',
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name,
    role: [ :member, :manager ].sample
  )
  additional_users << user
end

all_users = [ admin, manager, member ] + additional_users

puts "Created #{User.count} users"
puts "  - 1 Admin: #{admin.email}"
puts "  - 1 Manager: #{manager.email}"
puts "  - 1 Member: #{member.email}"
puts "  - #{additional_users.count} Additional users"

puts "\nCreating tasks..."

# Create tasks with various statuses and priorities
statuses = [ :pending, :in_progress, :completed, :archived ]
priorities = [ :low, :medium, :high, :urgent ]
tasks = []

30.times do |i|
  creator = all_users.sample
  assignee = rand < 0.7 ? all_users.sample : nil # 70% chance of being assigned

  status = statuses.sample
  due_date = case rand(3)
  when 0 then rand(1..30).days.ago # Overdue
  when 1 then rand(1..30).days.from_now # Future
  else nil # No due date
  end

  task = Task.create!(
    title: Faker::Lorem.sentence(word_count: 3, supplemental: true),
    description: Faker::Lorem.paragraph(sentence_count: 3),
    status: status,
    priority: priorities.sample,
    due_date: due_date,
    creator: creator,
    assignee: assignee,
    completed_at: status == :completed ? rand(1..10).days.ago : nil
  )

  tasks << task
end

puts "Created #{Task.count} tasks"
puts "  - #{Task.pending.count} pending"
puts "  - #{Task.in_progress.count} in progress"
puts "  - #{Task.completed.count} completed"
puts "  - #{Task.archived.count} archived"
puts "  - #{Task.overdue.count} overdue"

puts "\nCreating comments..."

# Add comments to some tasks
tasks.sample(15).each do |task|
  comment_count = rand(1..5)
  comment_count.times do
    Comment.create!(
      content: Faker::Lorem.paragraph(sentence_count: 2),
      task: task,
      user: all_users.sample
    )
  end
end

puts "Created #{Comment.count} comments"

puts "\n✓ Seeding completed successfully!"
puts "\n" + "="*50
puts "LOGIN CREDENTIALS"
puts "="*50
puts "Admin:   admin@example.com / password123"
puts "Manager: manager@example.com / password123"
puts "Member:  member@example.com / password123"
puts "="*50
