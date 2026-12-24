# frozen_string_literal: true

require 'rails_helper'

RSpec.describe City, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:state) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
  end

  describe '.search_by_name' do
    before do
      state = FactoryBot.create(:state)
      ['León de los Aldama', 'Nuevo Casas Grandes', 'Francisco I. Madero', 'Peñón Blanco'].each do |name|
        FactoryBot.create(:city, name: name, state: state)
      end
    end

    def names(query) = described_class.search_by_name(query).pluck(:name)

    it 'ignores accents and case, in the query and in the name' do
      expect(%w[leon León LEÓN].map { |query| names(query) }).to all(eq(['León de los Aldama']))
      expect(names('penon')).to eq(['Peñón Blanco'])
    end

    it 'matches any part of the name' do
      expect(names('asas gran')).to eq(['Nuevo Casas Grandes'])
    end

    it 'ignores punctuation' do
      expect(names('francisco i madero')).to eq(['Francisco I. Madero'])
    end

    it 'finds nothing when the query has no letters or digits' do
      expect(names('%')).to be_empty
    end
  end
end
