class CreateTrainingCycles < ActiveRecord::Migration[8.1]
  def change
    create_table :training_cycles do |t|
      t.references :user, null: false, foreign_key: true
      t.references :program_template, null: false, foreign_key: true
      t.string :name
      t.date :start_date
      t.date :end_date
      t.boolean :active, default: true
      t.json :training_maxes, default: {}

      t.timestamps
    end
  end
end
