class User < ApplicationRecord

  has_many :ai_tests, dependent: :destroy

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  def self.from_omniauth(auth)
    user = where(provider: auth.provider, uid: auth.uid).first

    user ||= find_by(email: auth.info.email)

    user ||= User.new(email: auth.info.email)

    user.update(
      provider: auth.provider,
      uid: auth.uid,
      name: auth.info.name,
      image: auth.info.image,
      password: Devise.friendly_token[0, 20]
    ) if user.new_record? || user.provider.nil?

    user.skip_confirmation!
    user.save
    user
  end

  validates :name, presence: true

end
