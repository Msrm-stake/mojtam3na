class AddAdultLearnerToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :adult_learner, :boolean, default: false, null: false unless column_exists?(:users, :adult_learner)
  end
end
