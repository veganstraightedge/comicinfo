RSpec.describe ComicInfo::SeriesName do
  def sorted(name)  = described_class.new(name).sorted
  def natural(name) = described_class.new(name).natural

  describe '#sorted' do
    it 'moves a leading The to the end' do
      expect(sorted('The Sandman')).to            eq 'Sandman, The'
      expect(sorted('The Amazing Spider-Man')).to eq 'Amazing Spider-Man, The'
    end

    it 'moves The only in the main title, before a subtitle' do
      expect(sorted('The Batman - Year One')).to         eq 'Batman, The - Year One'
      expect(sorted('The Metabaron - The Bastard')).to   eq 'Metabaron, The - The Bastard'
      expect(sorted('Batman - The Long Halloween')).to   eq 'Batman - The Long Halloween'
      expect(sorted('The Batman - Year One - Part 2')).to eq 'Batman, The - Year One - Part 2'
    end

    it 'matches The in any case' do
      expect(sorted('THE SANDMAN')).to eq 'SANDMAN, The'
      expect(sorted('the Sandman')).to eq 'Sandman, The'
    end

    it 'leaves a name without a leading The word alone' do
      expect(sorted('Saga')).to            eq 'Saga'
      expect(sorted('Theatre Bizarre')).to eq 'Theatre Bizarre'
      expect(sorted('The')).to             eq 'The'
      expect(sorted('Sandman, The')).to    eq 'Sandman, The'
      expect(sorted('')).to                eq ''
    end
  end

  describe '#natural' do
    it 'moves a trailing The to the front' do
      expect(natural('Sandman, The')).to            eq 'The Sandman'
      expect(natural('Amazing Spider-Man, The')).to eq 'The Amazing Spider-Man'
    end

    it 'moves The only in the main title, before a subtitle' do
      expect(natural('Batman, The - Year One')).to       eq 'The Batman - Year One'
      expect(natural('Metabaron, The - The Bastard')).to eq 'The Metabaron - The Bastard'
      expect(natural('Batman - Long Halloween, The')).to eq 'Batman - Long Halloween, The'
    end

    it 'matches The in any case' do
      expect(natural('Sandman, THE')).to eq 'The Sandman'
    end

    it 'drops space left before the comma' do
      expect(natural('Sandman , The')).to eq 'The Sandman'
    end

    it 'leaves a name without a trailing The alone' do
      expect(natural('Saga')).to        eq 'Saga'
      expect(natural('The Sandman')).to eq 'The Sandman'
      expect(natural(', The')).to       eq ', The'
      expect(natural('')).to            eq ''
    end

    it 'undoes #sorted' do
      ['The Sandman', 'The Batman - Year One', 'Saga'].each do |name|
        expect(natural(sorted(name))).to eq name
      end
    end
  end
end
