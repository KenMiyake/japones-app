# typed: false

# Cómo se ven en el repaso las tarjetas de kanji_study (pack srs).
Rails.application.config.to_prepare do
  Srs::CardFaces.register("KanjiStudy::Kanji", "KanjiStudy::KanjiCardFacesComponent")
  Srs::CardFaces.register("KanjiStudy::ConfusableGroup", "KanjiStudy::ConfusableGroupCardFacesComponent")
  Srs::CardFaces.register("KanjiStudy::Word", "KanjiStudy::WordCardFacesComponent")
end
