class AddIaModelInIaTest < ActiveRecord::Migration[8.1]
  def change
    add_column :ai_tests, :ai_model, :string
  end
end
