# frozen_string_literal: true

class City < ApplicationRecord
  validates :name, presence: true
  belongs_to :state

  # Cities whose name contains the text, ignoring accents, case and punctuation.
  # SQLite's LIKE can't fold accents, so names are compared in Ruby: fine for the
  # ~660 cities in the catalog, but a much larger table would need an FTS index.
  def self.search_by_name(text)
    needle = ZipCode.alpharize(text.to_s)
    return none if needle.blank?

    where(id: pluck(:id, :name).filter_map { |id, name| id if ZipCode.alpharize(name).include?(needle) })
  end
end
