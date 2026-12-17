class AddSelfLearnerToStudents < ActiveRecord::Migration[8.1]
  def change
    add_column :students, :self_learner, :boolean, default: false, null: false unless column_exists?(:students, :self_learner)
    add_index :students, :parent_id, unique: true, where: "self_learner",
              name: "index_students_one_self_learner_per_parent" unless index_exists?(:students, :parent_id, name: "index_students_one_self_learner_per_parent")
  end
end
