require 'nokogiri'
require_relative 'issue'
require_relative 'series_name'

module ComicInfo
  # Cleans up a comic's file name into the canonical "Series, The v02 001 (2012)" form.
  #
  #   cleaner = ComicInfo::FilenameCleaner.new
  #   cleaner.clean 'The Sandman 001 v2 (1989)' #=> "Sandman, The v02 001 (1989)"
  #
  # Names are base names, without a file extension.
  class FilenameCleaner
    YEAR        = /\((\d{4})\)/
    VOLUME      = /\bv(\d+(?:\.\d+)?)\b/i
    NUMBER      = /\b(\d{3}(?:\.\d+)?)\b/
    HASH_NUMBER = /#(\d+(?:\.\d+)?)\b/

    # A volume without a decimal, for #parse: an issue's volume is a whole number
    WHOLE_VOLUME = /\bv(\d+)\b(?!\.\d)/i
    PUBLISHER    = /\[([^\]]+)\]/

    # - tags: text to remove from names, in any case, such as "(Digital)".
    # - exceptions: tags never to remove, in any case, such as an entry of a shared tags list.
    # - publishers: publisher names. "(Image)" in a name, in any case, becomes "[Image]".
    # - publisher_aliases: other names for publishers, by canonical name, such as
    #   { 'DC Comics' => ['DC'] }. "(DC)" becomes "[DC Comics]".
    #
    # Space around tags and exceptions is ignored, and blank ones are left out.
    def initialize tags: [], exceptions: [], publishers: [], publisher_aliases: {}
      @exceptions        = trimmed exceptions
      @publisher_aliases = publisher_aliases.to_h
      @publishers        = publishers.compact
      @tags              = trimmed tags
    end

    # The name in canonical form: the series, with a leading "The" moved to the end, then the
    # volume as "v02", the issue number as "001" and the year as "(2012)", each only when the name
    # has one.
    #
    # First "(ADULT)" and "[Adult]" become "@Adult", underscores become spaces, spaces just inside
    # brackets and before commas go, publishers in parentheses go in square brackets, a month and
    # year or a range of years becomes the start year, "Vol. 2" and "Volume 2" become "v02", and
    # the tags are removed. Then:
    #
    # - The year is the first "(yyyy)".
    # - The volume is the first "v2" or "v1.5", padded to two digits.
    # - The issue number is the first three digits standing alone, such as "001" or "699.1", or
    #   else a number after "#", padded to three digits.
    # - Everything else is the series, kept in order.
    def clean name
      text   = collapsed(without_tags(collapsed(normalized(name.to_s)))).strip
      year   = text[YEAR, 1]
      volume = text[VOLUME, 1]
      number = text[NUMBER, 1] || text[HASH_NUMBER, 1]
      series = SeriesName.new(series_in(text, volume:, number:, year:)).sorted

      parts = [series]
      parts << "v#{padded volume, width: 2}" if volume
      parts << padded(number, width: 3) if number
      parts << "(#{year})" if year

      parts.reject(&:empty?).join ' '
    end

    # The issue a name in canonical form describes, as a ComicInfo::Issue with only the details
    # the name has: series, volume, number, year and publisher. Clean a name first to read one
    # that isn't: cleaner.parse(cleaner.clean(name)).
    #
    # - The series is the name without the parts below, with ", The" moved back to the front:
    #   "Sandman, The" is "The Sandman". Anything else in the name, such as "@Adult", stays in it.
    # - The volume is the first whole "v02". One with a decimal, "v01.5", stays in the series.
    # - The number is read as #clean finds it, without leading zeros: "001" is "1", "000.5" is "0.5".
    # - The year is the first "(yyyy)".
    # - The publisher is the first "[Publisher]", by its canonical name when it is one of the
    #   publishers or their aliases.
    def parse name
      text      = collapsed(name).strip
      year      = text[YEAR, 1]
      volume    = text[WHOLE_VOLUME, 1]
      number    = text[NUMBER, 1] || text[HASH_NUMBER, 1]
      publisher = text[PUBLISHER, 1].to_s.strip
      series    = series_in text.sub(PUBLISHER, ''), volume:, number:, year:, volume_pattern: WHOLE_VOLUME

      issue_with series:    SeriesName.new(series).natural,
                 volume:    volume&.to_i,
                 number:    number && unpadded(number),
                 year:      year&.to_i,
                 publisher: canonical_publisher(publisher)
    end

    private

    attr_reader :exceptions, :publisher_aliases, :publishers, :tags

    def trimmed(values) = values.compact.map(&:strip).reject(&:empty?)

    # The text without any tag that isn't also an exception
    def without_tags text
      removed = tags.reject { |tag| exceptions.any? { it.casecmp? tag } }

      removed.reduce(text) { |remaining, tag| remaining.gsub(/#{Regexp.escape tag}/i, '') }
    end

    # The name with its markings written one way: "@Adult", spaces for underscores, no space
    # inside brackets or before a comma, publishers in square brackets, a start year only, and
    # volumes as "v02"
    def normalized name
      text = name.gsub('(ADULT)', '@Adult')
                 .gsub('(Adult)', '@Adult')
                 .gsub('[ADULT]', '@Adult')
                 .gsub('[Adult]', '@Adult')
                 .tr('_', ' ')
                 .gsub(' [ ', ' [')
                 .gsub(' ] ', '] ')
                 .gsub(' ( ', ' (')
                 .gsub(' ) ', ') ')
                 .gsub(' , ', ', ')

      with_volumes with_start_years(with_bracketed_publishers(text))
    end

    # "(Image)" becomes "[Image]", and "(DC)", an alias, "[DC Comics]"
    def with_bracketed_publishers text
      publishers.each do |publisher|
        text = text.gsub(/\(#{Regexp.escape publisher}\)/i) { "[#{publisher}]" }
      end

      publisher_aliases.each do |canonical_name, aliases|
        Array(aliases).compact.each do |alias_name|
          text = text.gsub(/\(#{Regexp.escape alias_name}\)/i) { "[#{canonical_name}]" }
        end
      end

      text
    end

    # "(02-2000)", "(2000-02)" and "(2001-2006)" become "(2000)" and "(2001)"
    def with_start_years text
      text.gsub(/\((\d{2})\s*-\s*(\d{4})\)/) { "(#{Regexp.last_match(2)})" }
          .gsub(/\((\d{4})\s*-\s*(\d{2})\)/) { "(#{Regexp.last_match(1)})" }
          .gsub(/\((\d{4})\s*-\s*\d{4}\)/) { "(#{Regexp.last_match(1)})" }
    end

    # "Vol. 2", "Volume 2", "(Volume 2)" and "(Vol. 2)" become "v02"
    def with_volumes text
      text.gsub(/Vol\.\s*(\d+)/i) { "v#{Regexp.last_match(1).rjust(2, '0')}" }
          .gsub(/Volume\s+(\d+)/i) { "v#{Regexp.last_match(1).rjust(2, '0')}" }
          .gsub(/\(Volume\s+(\d+)\)/i) { "v#{Regexp.last_match(1).rjust(2, '0')}" }
          .gsub(/\(Vol\.\s*(\d+)\)/i) { "v#{Regexp.last_match(1).rjust(2, '0')}" }
    end

    # What's left of the name once its volume, number and year are taken out
    def series_in text, volume:, number:, year:, volume_pattern: VOLUME
      series = text.dup
      series = series.gsub(volume_pattern, '') if volume
      series = series.gsub(NUMBER, '').gsub(HASH_NUMBER, '') if number
      series = series.gsub(YEAR, '') if year
      series = series.gsub(' () - ', ' ').gsub(' () ', ' ')

      collapsed(series).strip
    end

    # A number with the whole number it starts with padded with zeros: "1.5" to "001.5" for 3
    def padded number, width:
      whole, fraction = number.split '.', 2
      padded_whole    = whole.to_i.to_s.rjust(width, '0')

      fraction ? "#{padded_whole}.#{fraction}" : padded_whole
    end

    # A number without the zeros its whole number starts with: "001" to "1", "000.5" to "0.5"
    def unpadded number
      whole, fraction = number.split '.', 2

      [whole.to_i.to_s, fraction].compact.join '.'
    end

    # The publisher by its canonical name, when it's one of the publishers or an alias of one
    def canonical_publisher publisher
      known = publishers.find { it.casecmp? publisher }
      return known if known

      canonical_name, = publisher_aliases.find do |_, aliases|
        Array(aliases).compact.any? { it.casecmp? publisher }
      end

      canonical_name || publisher
    end

    # A ComicInfo::Issue with only the details given
    def issue_with series:, volume:, number:, year:, publisher:
      fields = {
        'Number'    => number,
        'Publisher' => publisher,
        'Series'    => series,
        'Volume'    => volume,
        'Year'      => year
      }

      document = Nokogiri::XML::Document.new
      root     = document.create_element 'ComicInfo'

      fields.each do |element, value|
        root.add_child document.create_element(element, value) unless value.to_s.empty?
      end
      document.root = root

      Issue.new document.to_xml
    end

    def collapsed(text) = text.to_s.gsub(/[[:space:]]+/, ' ')
  end
end
