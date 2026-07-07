class CreateDemo3s < ActiveRecord::Migration[8.1]
  def change
    create_table :demo3s do |t|
      t.string :title
      t.text :body
      t.boolean :active

      t.timestamps
    end
  end
end
