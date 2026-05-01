class AiTest < ApplicationRecord
  belongs_to :user

  enum :status, { pending: 0, processing: 1, completed: 2, failed: 3 }, default: :pending

  validates :provider, :prompt, presence: true

  enum :response_format, { text: "text", json: "json" }, default: :text

  def json_format?
    response_format == "json"
  end
end
