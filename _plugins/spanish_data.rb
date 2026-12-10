# Adjusts the dictionary data for the Spanish build (lang: es).
# Runs before CollectionBuilder generates the entry pages.
module SpanishData
  class Generator < Jekyll::Generator
    priority :highest

    AUDIO_FIELDS = %w[object_location comp_audio cont_audio pot_audio].freeze

    def generate(site)
      return unless site.config['lang'] == 'es'

      root = site.config['url'].to_s + site.config['root_baseurl'].to_s

      site.data[site.config['metadata']].each do |row|
        # Spanish gloss as the title; keep the English one if Spanish is blank
        gloss = row['spanish'].to_s.strip
        unless gloss.empty?
          %w[title description sort_title].each { |f| row[f] = gloss }
        end

        # Point recordings at the copy on the English site
        AUDIO_FIELDS.each do |f|
          path = row[f].to_s.strip
          row[f] = root + path if path.start_with?('/objects/')
        end
      end
    end
  end
end