# typed: true

# Pack minna (ver docs/decisions/0005).
module Minna
  # Nombres relativos, como en KanjiStudy: dom_id "checklist_item_1", params[:checklist_item].
  def self.use_relative_model_naming?
    true
  end

  def self.table_name_prefix
    "minna_"
  end
end
