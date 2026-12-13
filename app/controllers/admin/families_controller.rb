module Admin
  # Parents and their children: who signed up, who added a child, emails, deletion.
  class FamiliesController < BaseController
    FILTERS = %w[all no_child no_booking].freeze
    LIMIT = 300

    before_action :set_family, only: %i[show destroy send_welcome send_how_it_works]

    def index
      @filter = FILTERS.include?(params[:filter]) ? params[:filter] : "all"
      @q = params[:q].to_s.strip.first(100)

      base = User.role_parent.where(deleted_at: nil)
      without_child = base.where.not(id: Student.select(:parent_id))
      without_booking = base.where.not(id: Lesson.select(:booked_by_id))
      @counts = { all: base.count, no_child: without_child.count, no_booking: without_booking.count }
      @total = @counts[:all]

      scope = { "no_child" => without_child, "no_booking" => without_booking }.fetch(@filter, base)
      if @q.present?
        like = "%#{User.sanitize_sql_like(@q.downcase)}%"
        scope = scope.where("LOWER(users.email) LIKE :l OR LOWER(users.first_name) LIKE :l OR LOWER(users.last_name) LIKE :l", l: like)
      end

      @families = scope.order(created_at: :desc).limit(LIMIT).to_a
      ids = @families.map(&:id)
      @children_count = Student.where(parent_id: ids).group(:parent_id).count
      @bookings_count = Lesson.where(booked_by_id: ids).group(:booked_by_id).count
    end

    def show
      @students = @family.students.includes(:native_language).order(:created_at)
      @lessons = Lesson.where(booked_by_id: @family.id).includes(:student, teacher_profile: :user).order(created_at: :desc).limit(50)
      @has_payments = payments?
    end

    def send_welcome
      FamilyMailer.with(user: @family).welcome.deliver_later
      @family.update_column(:welcome_email_sent_at, Time.current)
      redirect_to admin_family_path(@family), notice: t("admin.families.welcome_sent", email: @family.email), status: :see_other
    end

    def send_how_it_works
      FamilyMailer.with(user: @family).how_it_works.deliver_later
      @family.update_column(:how_it_works_email_sent_at, Time.current)
      redirect_to admin_family_path(@family), notice: t("admin.families.how_sent", email: @family.email), status: :see_other
    end

    # Deletes the parent and the children. Families with payment records are kept (accounting).
    def destroy
      if payments?
        redirect_to admin_family_path(@family), alert: t("admin.families.has_payments"), status: :see_other
        return
      end

      begin
        User.transaction do
          Order.where(parent_id: @family.id, status: "expired").delete_all
          @family.destroy!
        end
        Rails.logger.info("Admin ##{current_user.id} deleted parent ##{@family.id}")
        redirect_to admin_families_path, notice: t("admin.families.deleted", name: @family.full_name), status: :see_other
      rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::InvalidForeignKey
        redirect_to admin_family_path(@family), alert: t("admin.families.not_deleted"), status: :see_other
      end
    end

    private

    # Only real parent accounts: never an admin or a teacher.
    def set_family
      @family = User.role_parent.where(deleted_at: nil).find(params[:id])
    end

    def payments?
      Order.where(parent_id: @family.id).where.not(status: "expired").exists?
    end
  end
end
