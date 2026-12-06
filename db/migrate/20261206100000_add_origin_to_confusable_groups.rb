# typed: true

# De dónde viene cada familia de kanji que se confunden: de la guía (la importación, con su
# CSV de extras) o de la app. Las que ya existen vienen todas de la importación.
class AddOriginToConfusableGroups < ActiveRecord::Migration[8.1]
  def up
    add_column :confusable_groups, :origin, :string, null: false, default: "app"
    execute "UPDATE confusable_groups SET origin = 'guide'"
    add_check_constraint :confusable_groups, "origin IN ('guide', 'app')", name: "confusable_groups_origin"
  end

  def down
    remove_check_constraint :confusable_groups, name: "confusable_groups_origin"
    remove_column :confusable_groups, :origin
  end
end
