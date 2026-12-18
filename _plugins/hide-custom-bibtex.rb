module Jekyll
  module HideCustomBibtex
    def hideCustomBibtex(input)
	    keywords = @context.registers[:site].config['filtered_bibtex_keywords']

	    keywords.each do |keyword|
		    input = input.gsub(/^.*\b#{keyword}\b *= *\{.*$\n/, '')
	    end

      # "Hwang*, Yechan" marks equal contribution on the page; drop the "*" from the copyable BibTeX.
      input = input.gsub(/^(\s*author *= *\{.*)$/) { $1.delete('*') }

      return input
    end
  end
end

Liquid::Template.register_filter(Jekyll::HideCustomBibtex)
