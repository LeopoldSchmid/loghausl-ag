class CreateProgramTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :program_templates do |t|
      t.string :name, null: false
      t.text :description
      t.boolean :system_default, default: false
      t.json :logic, default: {}

      t.timestamps
    end
  end
end
