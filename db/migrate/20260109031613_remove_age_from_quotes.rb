class RemoveAgeFromQuotes < ActiveRecord::Migration[8.1]
  def change
    remove_column :quotes, :age, :integer
  end
end
