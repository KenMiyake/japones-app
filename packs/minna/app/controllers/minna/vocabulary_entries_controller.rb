# typed: true

module Minna
  # Completar una entrada de vocabulario (sobre todo su lectura, cuando el importador no
  # pudo deducirla). Con lectura, la entrada se enlaza con su palabra de kanji_study.
  class VocabularyEntriesController < ApplicationController
    include ActionView::RecordIdentifier

    before_action :set_entry

    def edit
    end

    def update
      if @entry.update(entry_params)
        @entry.link_word!(lesson: @entry.vocabulary_section.lesson)
        redirect_to lesson_path(@entry.vocabulary_section.lesson, anchor: dom_id(@entry)),
                    notice: "#{@entry.term} actualizada.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    private

    def set_entry
      @entry = VocabularyEntry.find(params[:id])
    end

    def entry_params
      params.expect(vocabulary_entry: %i[reading meaning_es note])
    end
  end
end
