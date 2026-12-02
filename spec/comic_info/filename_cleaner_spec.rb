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

    it 'marks an adult comic with @Adult' do
      expect(cleaner.clean('Saga [ADULT] 001 (2012)')).to eq 'Saga @Adult 001 (2012)'
      expect(cleaner.clean('Saga (Adult) 001 (2012)')).to eq 'Saga @Adult 001 (2012)'
      expect(cleaner.clean('Babes, Gore and Dinosaurs 001 (2021) (ADULT) (The Sloppy Bear-QuantumDeep)')).to(
        eq('Babes, Gore and Dinosaurs @Adult (The Sloppy Bear-QuantumDeep) 001 (2021)')
      )
    end

    it 'turns underscores into spaces' do
      expect(cleaner.clean('Spider-Man-Fantastic_Four_001_(2010)')).to eq 'Spider-Man-Fantastic Four 001 (2010)'
      expect(cleaner.clean('Uncanny X-Men - From the Ashes... (1983) (TPB) (I_Like_to_Draw)')).to(
        eq('Uncanny X-Men - From the Ashes... (TPB) (I Like to Draw) (1983)')
      )
    end

    it 'closes up spaced brackets, parentheses and commas' do
      expect(cleaner.clean('Last Mundane , The v01 (2023)')).to eq 'Last Mundane, The v01 (2023)'
      expect(cleaner.clean('Muppets Noir , The 001 (2026)')).to eq 'Muppets Noir, The 001 (2026)'
      expect(cleaner.clean('Saga [ Image ] 001 (2012)')).to     eq 'Saga [Image] 001 (2012)'
      expect(cleaner.clean('X-Men - Regenesis 01 (2011) ( NYCC 2011 Variant) (ScanDog)')).to(
        eq('X-Men - Regenesis 01 (NYCC 2011 Variant) (ScanDog) (2011)')
      )
    end

    it 'keeps only the year of a month and year' do
      expect(cleaner.clean('Angel Love 001 (08-1986)')).to              eq 'Angel Love 001 (1986)'
      expect(cleaner.clean('Valley of the Dinosaurs 005 (1975-12)')).to eq 'Valley of the Dinosaurs 005 (1975)'
      expect(cleaner.clean('63 Protectors 013 (1993 - 09)')).to         eq '63 Protectors 013 (1993)'
    end

    it 'keeps only the first year of a range' do
      expect(cleaner.clean('Jughead\'s Time Police (1988-1991)')).to eq "Jughead's Time Police (1988)"
      expect(cleaner.clean('AIRTIGHT GARAGE (1976-80) (Heavy Metal collection)')).to(
        eq('AIRTIGHT GARAGE (Heavy Metal collection) (1976)')
      )
    end

    it 'writes a volume as v and two digits' do
      expect(cleaner.clean('The Metabarons Vol. 1 Othon (2011)')).to     eq 'Metabarons Othon, The v01 (2011)'
      expect(cleaner.clean('Scholastic X-Men Encyclopedia Volume 2')).to eq 'Scholastic X-Men Encyclopedia v02'
      expect(cleaner.clean('Modern Masters VOLUME 25 Jeff Smith')).to    eq 'Modern Masters Jeff Smith v25'
      expect(cleaner.clean('Saga vol.3 001')).to                         eq 'Saga v03 001'
      expect(cleaner.clean('Saga (Vol. 3) 001')).to                      eq 'Saga v03 001'
      expect(cleaner.clean('Young Romance (1940-1950) Vol. 1 Part 1 (2012)')).to eq 'Young Romance Part 1 v01 (1940)'
    end

    context 'with publishers' do
      let(:cleaner) do
        described_class.new publishers:        ['Bad Bug Midnight', 'Fantagraphics', 'Image', 'Topps'],
                            publisher_aliases: { 'DC Comics' => ['DC'], 'Fantagraphics' => ['Fantagraphics Books'] }
      end

      it 'puts a publisher in square brackets' do
        expect(cleaner.clean("Jack Kirby's Bombast 001 (1993) (Topps)")).to eq "Jack Kirby's Bombast [Topps] 001 (1993)"
        expect(cleaner.clean('Bug Wars 001 (2026) (image)')).to             eq 'Bug Wars [Image] 001 (2026)'
        expect(cleaner.clean('Danger Jane 01 (2026) (ADULT) (Bad Bug Midnight)')).to(
          eq('Danger Jane 01 @Adult [Bad Bug Midnight] (2026)')
        )
      end

      it 'puts a publisher alias in square brackets as its canonical name' do
        expect(cleaner.clean('Batman 001 (2016) (DC)')).to eq 'Batman [DC Comics] 001 (2016)'
        expect(cleaner.clean('Love and Rockets 001 (1982) (Fantagraphics Books)')).to(
          eq('Love and Rockets [Fantagraphics] 001 (1982)')
        )
      end

      it 'leaves other parentheses alone' do
        expect(cleaner.clean('Batman 001 (2016) (DC Black Label)')).to eq 'Batman (DC Black Label) 001 (2016)'
      end
    end

    context 'with tags' do
      let(:cleaner) do
        described_class.new tags:       ['(Digital)', '(Zone-Empire)', 'GetComics.INFO', '(Maybe)', '(of 04)', '(F)'],
                            exceptions: ['(maybe)']
      end

      it 'removes the tags, in any case' do
        expect(cleaner.clean('Batman 001 (2016) (Digital) (Zone-Empire)')).to         eq 'Batman 001 (2016)'
        expect(cleaner.clean('Fantastic Four 005AU (2013) (digital)')).to             eq 'Fantastic Four 005AU (2013)'
        expect(cleaner.clean("Jughead's Time Police (1988-1991) GetComics.INFO")).to eq "Jughead's Time Police (1988)"
        expect(cleaner.clean('Danger Jane 01 (of 04) (2026) (ADULT) (Digital)')).to   eq 'Danger Jane 01 @Adult (2026)'
        expect(cleaner.clean('Harley Quinn 001 (2021) (Digital) (F)')).to             eq 'Harley Quinn 001 (2021)'
      end

      it 'keeps the exceptions, in any case' do
        expect(cleaner.clean('Dumbing of Age (Maybe) 001 (2020) (Digital)')).to eq 'Dumbing of Age (Maybe) 001 (2020)'
      end

      it 'ignores blank tags and exceptions, and space around them' do
        cleaner = described_class.new tags: [' (Digital) ', '', ' ', nil], exceptions: ['', nil]

        expect(cleaner.clean('Batman 001 (2016) (Digital)')).to eq 'Batman 001 (2016)'
      end
    end

    it 'gives only the parts there are' do
      expect(cleaner.clean('001 (2012)')).to eq '001 (2012)'
      expect(cleaner.clean('')).to           eq ''
    end
  end

  describe '#parse' do
    it 'reads the series, volume, number and year' do
      issue = cleaner.parse 'Sandman, The v02 001 (1989)'

      expect(issue).to be_a ComicInfo::Issue

      expect(issue.series).to eq 'The Sandman'
      expect(issue.volume).to eq 2
      expect(issue.number).to eq '1'
      expect(issue.year).to   eq 1989
    end

    it 'reads a volume padded with zeros' do
      expect(cleaner.parse('Saga v08 001').volume).to eq 8
      expect(cleaner.parse('Saga v09 001').volume).to eq 9
    end

    it 'leaves out what the name lacks' do
      issue = cleaner.parse 'Art of Moebius, The'

      expect(issue.series).to    eq 'The Art of Moebius'
      expect(issue.volume).to    eq(-1)
      expect(issue.number).to    eq ''
      expect(issue.year).to      eq(-1)
      expect(issue.publisher).to eq ''
    end

    it 'moves The back only in the main title, before a subtitle' do
      issue = cleaner.parse 'Metabaron, The - The Proto-Guardianess 008 (2023)'

      expect(issue.series).to eq 'The Metabaron - The Proto-Guardianess'
      expect(issue.number).to eq '8'
    end

    it 'reads a number without its leading zeros, keeping a decimal' do
      expect(cleaner.parse('Saga 012 (2013)').number).to                           eq '12'
      expect(cleaner.parse('Saga 000 (2012)').number).to                           eq '0'
      expect(cleaner.parse('Amazing Spider-Man 699.1 (2013)').number).to           eq '699.1'
      expect(cleaner.parse('Epic Graphic Novel - Moebius 000.5 (1963)').number).to eq '0.5'
      expect(cleaner.parse('World-Class Comics #1').number).to                     eq '1'
      expect(cleaner.parse('2dartist - #066 (2011)').number).to                    eq '66'
    end

    it 'keeps a number with letters in the series' do
      issue = cleaner.parse 'Fantastic Four 005AU (2013)'

      expect(issue.series).to eq 'Fantastic Four 005AU'
      expect(issue.number).to eq ''
    end

    it 'keeps a volume with a decimal in the series' do
      issue = cleaner.parse 'Barb Wire - Ace of Spades v01.5 001 (1996)'

      expect(issue.series).to eq 'Barb Wire - Ace of Spades v01.5'
      expect(issue.volume).to eq(-1)
      expect(issue.number).to eq '1'
    end

    it 'reads the publisher from square brackets' do
      issue = cleaner.parse 'Bug Wars - The Coming of the Wardoom [Image] 001 (2026)'

      expect(issue.series).to    eq 'Bug Wars - The Coming of the Wardoom'
      expect(issue.publisher).to eq 'Image'
    end

    it 'keeps the rest of the name in the series' do
      expect(cleaner.parse('Saga @Adult 001 (2012)').series).to                   eq 'Saga @Adult'
      expect(cleaner.parse('Hood (David M. Willis), The').series).to              eq 'The Hood (David M. Willis)'
      expect(cleaner.parse('Saga [Image] [Digital] 001 (2012)').series).to        eq 'Saga [Digital]'
      expect(cleaner.parse('Danger Jane 01 @Adult [Bad Bug Midnight]').series).to eq 'Danger Jane 01 @Adult'
    end

    it 'gives an issue with nothing set for an empty name' do
      issue = cleaner.parse ''

      expect(issue.series).to eq ''
      expect(issue.number).to eq ''
    end

    context 'with publishers' do
      let(:cleaner) do
        described_class.new publishers:        ['Image'],
                            publisher_aliases: { 'DC Comics' => ['DC'] }
      end

      it 'reads a publisher as its canonical name' do
        expect(cleaner.parse('Saga [image] 001 (2012)').publisher).to eq 'Image'
        expect(cleaner.parse('Batman [dc] 001 (2016)').publisher).to   eq 'DC Comics'
        expect(cleaner.parse('Spawn [Todd] 001 (1992)').publisher).to  eq 'Todd'
      end

      it 'reads a name cleaned first' do
        name  = 'The Metabarons Vol. 1 Othon (2011) (Image)'
        issue = cleaner.parse cleaner.clean(name)

        expect(issue.series).to    eq 'The Metabarons Othon'
        expect(issue.volume).to    eq 1
        expect(issue.year).to      eq 2011
        expect(issue.publisher).to eq 'Image'
      end
    end

    it 'reads back what a file name template writes' do
      template = '{series:sort} v{volume:2} {number:3} ({year})'

      names = [
        'Sandman, The v02 001 (1989)',
        'Saga 001 (2012)',
        'Amazing Spider-Man 699.1 (2013)',
        'Barb Wire - Ace of Spades v01.5 001 (1996)',
        'Art of Moebius, The'
      ]

      names.each { expect(cleaner.parse(it).filename(template:)).to eq it }
    end
  end
end
