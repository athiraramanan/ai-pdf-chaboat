class PdfIngestionService
  def self.process(file)
    text = `pdftotext -layout "#{file.path}" -`

    document = Document.create!(title: file.original_filename)

    store_chunks(document, text)
    extract_tables(document, text)

    document
  end

  def self.store_chunks(document, text)
    text.scan(/.{1,1000}/m).each do |chunk|
      embedding = GeminiService.embed(chunk)
      next unless embedding

      vector = "[#{embedding.join(",")}]"

      DocumentChunk.create!(
        document: document,
        content: chunk,
        embedding: vector
      )
    end
  end

  def self.extract_tables(document, text)
    tables = text.scan(/Table\s+\d+.*?(?=Table\s+\d+|\z)/mi)

    tables.each do |table_text|
      title = table_text.lines.first.strip

      table = document.extracted_tables.create!(name: title)

      rows = table_text.split("\n").reject(&:blank?)

      rows.each do |row|
        table.extracted_rows.create!(
          raw_data: { row: row }
        )
      end
    end
  end
end
