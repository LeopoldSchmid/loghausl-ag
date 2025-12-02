class AddEstimated1rmToLoggedSets < ActiveRecord::Migration[8.1]
  def change
    add_column :logged_sets, :estimated_1rm, :decimal
  end
end
