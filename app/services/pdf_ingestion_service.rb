class PdfIngestionService
  def self.process(file)
    raise "No file provided" unless file

    text = extract_text(file.path)
    raise "Empty PDF content" if text.blank?

    document = Document.create!(title: file.original_filename)

    chunks = chunk_text(text)

    chunks.each do |chunk|
      next if chunk.blank?

      embedding = EmbeddingService.embed(chunk)
      next unless embedding

      vector_string = "[#{embedding.join(",")}]"

      DocumentChunk.create!(
        document: document,
        content: chunk,
        embedding: vector_string
      )
    end

    document
  end

  # -------------------------------------
  # TEXT EXTRACTION (Better for tables)
  # -------------------------------------
  def self.extract_text(path)
    # -layout preserves table structure
    text = `pdftotext -layout "#{path}" -`

    # Clean weird control characters
    text.gsub(/\f/, "\n")
        .gsub(/\r\n?/, "\n")
        .strip
  end

  # -------------------------------------
  # SMART CHUNKING (TABLE SAFE)
  # -------------------------------------
  def self.chunk_text(text)
    cleaned = text

    # 1️⃣ Split by table boundaries first
    sections = cleaned.split(/(?=\s*Table\s+\d+)/i)

    final_chunks = []

    sections.each do |section|
      next if section.blank?

      # If this section starts with "Table X"
      if section.match?(/^\s*Table\s+\d+/i)
        # Keep entire table together unless too big
        if section.length <= 1800
          final_chunks << section.strip
        else
          # Very large table → split safely
          section.scan(/.{1,1500}/m).each do |part|
            final_chunks << part.strip
          end
        end
      else
        # Non-table content → paragraph chunking
        paragraphs = section.split(/\n{2,}/)

        buffer = ""

        paragraphs.each do |para|
          if buffer.length + para.length > 1200
            final_chunks << buffer.strip
            buffer = ""
          end
          buffer += para + "\n\n"
        end

        final_chunks << buffer.strip unless buffer.empty?
      end
    end

    final_chunks.reject(&:blank?)
  end
end
