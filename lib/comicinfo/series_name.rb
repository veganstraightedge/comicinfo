module ComicInfo
  # A series name, written to read ("The Batman - Year One") or to sort ("Batman, The - Year One").
  #
  # Only the main title, before the first " - ", is changed, so a subtitle keeps its own "The".
  class SeriesName
    SUBTITLE_SEPARATOR = ' - '.freeze

    def initialize name
      @name = name.to_s
    end

    # The name with a leading "The" moved to the end of the main title: "Batman, The - Year One".
    def sorted
      with_main_title do |main_title|
        main_title =~ /\AThe\s+(.+)\z/i ? "#{Regexp.last_match(1)}, The" : main_title
      end
    end

    # The name with a trailing ", The" moved to the front of the main title: "The Batman - Year One".
    # It undoes #sorted.
    def natural
      with_main_title do |main_title|
        main_title =~ /\A(.+), The\z/i ? "The #{Regexp.last_match(1).strip}" : main_title
      end
    end

    def to_s = name

    private

    attr_reader :name

    def with_main_title
      main_title, subtitle = name.split SUBTITLE_SEPARATOR, 2
      changed              = yield main_title.to_s

      subtitle.nil? ? changed : [changed, subtitle].join(SUBTITLE_SEPARATOR)
    end
  end
end
