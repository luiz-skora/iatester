class AddTelemetriaAndFormatToAiTests < ActiveRecord::Migration[8.1]
  def change
    add_column :ai_tests, :estimated_tokens, :integer
    add_column :ai_tests, :prompt_tokens, :integer
    add_column :ai_tests, :completion_tokens, :integer
    add_column :ai_tests, :total_tokens, :integer
    add_column :ai_tests, :reasoning_tokens, :integer
    add_column :ai_tests, :response_format, :string
  end
end
