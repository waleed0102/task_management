#!/usr/bin/env ruby
# Quick script to get authentication token for a user
# Usage: rails runner scripts/get_token.rb [email]

email = ARGV[0] || 'admin@example.com'
user = User.find_by(email: email)

if user
  token = user.authentication_token || user.generate_authentication_token!
  puts "\n" + "="*60
  puts "Authentication Token for #{user.email}"
  puts "="*60
  puts "Token: #{token}"
  puts "Role:  #{user.role}"
  puts "="*60
  puts "\nUse this token in your API requests:"
  puts "Authorization: Bearer #{token}"
  puts "\n"
else
  puts "User not found: #{email}"
  puts "\nAvailable users:"
  User.all.each { |u| puts "  - #{u.email} (#{u.role})" }
end
