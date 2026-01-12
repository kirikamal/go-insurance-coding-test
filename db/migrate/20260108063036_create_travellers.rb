class CreateTravellers < ActiveRecord::Migration[8.1]
  def change
    create_table :travellers do |t|
      t.references :quote, null: false, foreign_key: true
      t.integer :age, null: false
      t.boolean :is_adult, default: false, null: false

      t.timestamps
    end

    add_index :travellers, :age
    add_index :travellers, :is_adult
  end
end
