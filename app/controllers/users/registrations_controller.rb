module Users
  class RegistrationsController < Devise::RegistrationsController
    SIGNUP_KINDS = %w[parent learner teacher].freeze

    # Accounts are closed from the My account page, which keeps legally required payment records.
    def destroy
      redirect_to account_path, alert: t("accounts.use_account_page"), status: :see_other
    end

    protected

    # The sign-up form must carry the tick for the terms of use and the privacy policy.
    # The form asks "parent, learner or teacher". A learner is an adult who learns for themselves: a parent account
    # with a learner profile of their own, so booking works exactly as it does for a child.
    def build_resource(hash = {})
      kind = (hash[:signup_kind].presence || params[:kind]).to_s
      kind = "" unless SIGNUP_KINDS.include?(kind)
      hash = hash.merge(role: (kind == "teacher" ? "teacher" : "parent")) if kind.present?
      super(hash)
      resource.signup_kind = kind.presence
      resource.adult_learner = (kind == "learner")
      resource.require_terms_acceptance = true
    end

    def after_sign_up_path_for(resource)
      resource.signup_kind == "learner" ? new_learner_profile_path : super
    end

    # The app already configures the permitted sign-up fields, so the sign-up choice is added here.
    def sign_up_params
      super.merge(signup_kind: params.dig(:user, :signup_kind))
    end
  end
end
