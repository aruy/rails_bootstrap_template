# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

[
  [Demo1, "Page CRUD"],
  [Demo2, "Modal CRUD"],
  [Demo3, "Inline CRUD"],
].each do |model, label|
  35.times do |index|
    model.find_or_create_by!(title: "#{label} sample #{index + 1}") do |record|
      record.body = "This is sample data for #{label.downcase}."
      record.active = index.even?
    end
  end
end
