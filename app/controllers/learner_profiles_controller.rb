# An adult who learns for themselves: their own learner profile (18+), no guardian consent.
class LearnerProfilesController < ApplicationController
  before_action :require_parent!
  before_action :redirect_if_existing, only: %i[new create]
  before_action :set_profile, only: %i[edit update]

  def new
    @student = current_user.students.build(self_learner: true, first_name: current_user.first_name)
  end

  def create
    @student = current_user.students.build(learner_params)
    @student.self_learner = true

    if @student.save
      redirect_to teachers_path, notice: t("learner_profiles.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @student.update(learner_params)
      redirect_to students_path, notice: t("learner_profiles.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def require_parent!
    redirect_to root_path, alert: t("students.parents_only") unless current_user.role_parent?
  end

  def redirect_if_existing
    redirect_to teachers_path, notice: t("learner_profiles.exists") if current_user.students.exists?(self_learner: true)
  end

  # Only the person's own profile (anything else is a 404).
  def set_profile
    @student = current_user.students.find_by!(self_learner: true)
  end

  def learner_params
    params.require(:student).permit(:first_name, :birth_date, :gender, :native_language_id,
                                    :arabic_level, :quran_level, :learning_goals)
  end
end
