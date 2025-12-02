class AddUserToProgramTemplate < ActiveRecord::Migration[8.1]
  def change
    add_reference :program_templates, :user, null: true, foreign_key: true
  end
end
