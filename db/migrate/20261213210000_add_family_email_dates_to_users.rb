class AddFamilyEmailDatesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :welcome_email_sent_at, :datetime unless column_exists?(:users, :welcome_email_sent_at)
    add_column :users, :how_it_works_email_sent_at, :datetime unless column_exists?(:users, :how_it_works_email_sent_at)
  end
end
