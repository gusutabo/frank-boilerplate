# frozen_string_literal: true

if User.first(email: 'admin@example.com').nil?
  user = User.new(name: 'Admin', email: 'admin@example.com')
  user.password = 'password123'
  user.save
  puts 'created admin@example.com (password: password123)'
else
  puts 'seed already applied'
end
