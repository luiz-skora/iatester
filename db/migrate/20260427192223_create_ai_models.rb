class CreateAiModels < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_models do |t|
      t.string :ai_provider
      t.string :model_default
      t.jsonb :models_active
      t.boolean :active

      t.timestamps
    end
  end
end
