class RestorePostContent < ActiveRecord::Migration[8.1]
  def up
    # Some development databases already have content from a local repair.
    if !column_exists?(:posts, :content)
      rename_column :posts, :confirmation_sent_at, :content
    elsif column_exists?(:posts, :confirmation_sent_at)
      execute <<~SQL
        UPDATE posts SET content = confirmation_sent_at
        WHERE content IS NULL AND confirmation_sent_at IS NOT NULL
      SQL
    end

    add_index :users, :email, unique: true, if_not_exists: true
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
