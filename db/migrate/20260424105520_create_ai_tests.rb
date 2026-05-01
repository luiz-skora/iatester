class CreateAiTests < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_tests do |t|
      t.references :user, null: false, foreign_key: true
      t.string :provider
      t.text :system_instructions
      t.text :prompt
      t.float :temperature
      t.float :top_p
      t.integer :max_tokens
      t.text :response_text
      t.jsonb :raw_response
      t.integer :status

      t.timestamps
    end
  end
end
