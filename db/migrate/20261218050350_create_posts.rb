class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false, limit: 20
      t.text :confirmation_sent_at

      t.timestamps
    end
  end
end
