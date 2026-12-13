# Emails from the site owner to a parent, in the parent's own language.
# Usage: FamilyMailer.with(user: parent).welcome.deliver_later
class FamilyMailer < ApplicationMailer
  around_action :in_recipient_locale

  def welcome
    @user = params.fetch(:user)
    @has_child = @user.students.exists?
    mail(to: @user.email, subject: t(".subject"), reply_to: reply_address)
  end

  def how_it_works
    @user = params.fetch(:user)
    mail(to: @user.email, subject: t(".subject"), reply_to: reply_address)
  end

  private

  def reply_address
    ENV.fetch("ADMIN_NOTIFY_EMAIL", "contact@mojtam3na.com")
  end

  def in_recipient_locale(&block)
    I18n.with_locale(params.fetch(:user).locale, &block)
  end
end
