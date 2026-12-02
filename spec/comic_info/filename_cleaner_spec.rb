RSpec.describe ComicInfo::FilenameCleaner do
  let(:cleaner) { described_class.new }

  describe '#clean' do
    it 'keeps a name that is already clean' do
      expect(cleaner.clean('Saga 001 (2012)')).to             eq 'Saga 001 (2012)'
      expect(cleaner.clean('Sandman, The v02 001 (1989)')).to eq 'Sandman, The v02 001 (1989)'
      expect(cleaner.clean('Art of Moebius, The')).to         eq 'Art of Moebius, The'
    end

    it 'moves a leading The to the end of the series' do
      expect(cleaner.clean('The Sandman v02 001 (1989)')).to   eq 'Sandman, The v02 001 (1989)'
      expect(cleaner.clean('THE WALKING DEAD 001 (2003)')).to  eq 'WALKING DEAD, The 001 (2003)'
      expect(cleaner.clean('The Art of Moebius (1989)')).to    eq 'Art of Moebius, The (1989)'
      expect(cleaner.clean('The Hood (David M. Willis)')).to   eq 'Hood (David M. Willis), The'
    end

    it 'moves The only in the main title, before a subtitle' do
      expect(cleaner.clean('The Metabaron 008 - The Proto-Guardianess (2023)')).to(
        eq('Metabaron, The - The Proto-Guardianess 008 (2023)')
      )
    end

    it 'moves the volume, number and year to the end, in that order' do
      expect(cleaner.clean('Zoot Comics 013b (1948) - Rulah Jungle Goddess [Fox Comics]')).to(
        eq('Zoot Comics 013b - Rulah Jungle Goddess [Fox Comics] (1948)')
      )
      expect(cleaner.clean('Barb Wire - Ace of Spades (1996) 001 v01.5')).to eq 'Barb Wire - Ace of Spades v01.5 001 (1996)'
      expect(cleaner.clean('Blacksad v05.1 - Special Edition - What\'s News (2021)')).to(
        eq("Blacksad - Special Edition - What's News v05.1 (2021)")
      )
    end

    it 'pads the volume to two digits' do
      expect(cleaner.clean('Saga v2 001')).to   eq 'Saga v02 001'
      expect(cleaner.clean('Saga V002 001')).to eq 'Saga v02 001'
      expect(cleaner.clean('Saga v1.5 001')).to eq 'Saga v01.5 001'
    end

    it 'pads the issue number to three digits' do
      expect(cleaner.clean('World-Class Comics #1')).to       eq 'World-Class Comics 001'
      expect(cleaner.clean('Saga #12 (2013)')).to             eq 'Saga 012 (2013)'
      expect(cleaner.clean('2dartist - #066 (2011) June')).to eq '2dartist - # June 066 (2011)'
    end

    it 'keeps a number with a decimal together' do
      expect(cleaner.clean('Amazing Spider-Man 699.1 (2013)')).to           eq 'Amazing Spider-Man 699.1 (2013)'
      expect(cleaner.clean('Epic Graphic Novel - Moebius 000.5 (1963)')).to eq 'Epic Graphic Novel - Moebius 000.5 (1963)'
      expect(cleaner.clean('Saga #1.5')).to                                 eq 'Saga 001.5'
    end

    it 'collapses whitespace and drops empty parentheses' do
      expect(cleaner.clean("  Saga \t 001   (2012) ")).to eq 'Saga 001 (2012)'
      expect(cleaner.clean('Saga (v02) 001')).to          eq 'Saga v02 001'
    end

    it 'gives only the parts there are' do
      expect(cleaner.clean('001 (2012)')).to eq '001 (2012)'
      expect(cleaner.clean('')).to           eq ''
    end
  end
end
