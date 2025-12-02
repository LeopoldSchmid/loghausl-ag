class CreateExercises < ActiveRecord::Migration[8.1]
  def change
    create_table :exercises do |t|
      t.string :name, null: false
      t.string :name_en
      t.integer :category, null: false
      t.integer :movement_pattern
      t.json :muscle_groups, default: []
      t.json :equipment, default: []
      t.boolean :system_default, default: false
      t.references :user, foreign_key: true  # null for system exercises

      t.timestamps
    end
    
    add_index :exercises, [:name, :user_id], unique: true
    add_index :exercises, :category
    add_index :exercises, :system_default
  end
end
