# Adjusts data and labels for the Spanish build (lang: es).
# Runs before CollectionBuilder generates the entry pages.
module SpanishData
  class Generator < Jekyll::Generator
    priority :highest

    AUDIO_FIELDS = %w[object_location comp_audio cont_audio pot_audio].freeze
    LABEL_FILES = %w[config-nav config-browse config-metadata config-table].freeze

    def generate(site)
      return unless site.config['lang'] == 'es'

      translate_entries(site)
      translate_labels(site)
      translate_pages(site)
    end

    private

    def translate_entries(site)
      root = site.config['url'].to_s + site.config['root_baseurl'].to_s

      # { "semantic_domain" => { "colors" => "colores", ... }, ... }
      terms = Hash.new { |h, k| h[k] = {} }
      site.data['translations_es'].each { |t| terms[t['field']][t['english']] = t['spanish'] }

      site.data[site.config['metadata']].each do |row|
        # Spanish gloss as the title; keep the English one if Spanish is blank
        gloss = row['spanish'].to_s.strip
        unless gloss.empty?
          %w[title description sort_title].each { |f| row[f] = gloss }
        end

        # Semantic domains and parts of speech; unlisted terms stay in English
        terms.each do |field, map|
          value = row[field].to_s.strip
          row[field] = map.fetch(value, value) unless value.empty?
        end

        # Point recordings at the copy on the English site
        AUDIO_FIELDS.each do |f|
          path = row[f].to_s.strip
          row[f] = root + path if path.start_with?('/objects/')
        end
      end
    end

    def translate_labels(site)
      labels = site.data['locale']['es']['labels']

      LABEL_FILES.each do |name|
        site.data[name].each do |row|
          # The Spanish gloss is already the title here, so show the English one instead
          swapped = row['field'] == 'spanish'
          row['field'] = 'english' if swapped

          %w[display_name sort_name facet_name].each do |key|
            row[key] = labels.fetch(row[key], row[key]) if row[key]
          end
          row['display_name'] = 'Inglés' if swapped && row['display_name']
        end
      end
    end

    def translate_pages(site)
      pages = site.data['locale']['es']['pages']
      site.pages.each do |page|
        page.data.merge!(pages[page.name]) if pages[page.name] && page.relative_path.start_with?('pages/')
      end
    end
  end
end
