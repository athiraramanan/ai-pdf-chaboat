class PdfIngestionService
  def self.process(file)
    text = extract_text(file.path)

    document = Document.create!(title: file.original_filename)

    chunks = chunk_text(text)

    chunks.each do |chunk|
      embedding_array = EmbeddingService.embed(chunk)
      next unless embedding_array.present?

      vector_string = to_vector_string(embedding_array)

      DocumentChunk.create!(
        document: document,
        content: chunk,
        embedding: vector_string
      )
    end

    document
  end

  def self.extract_text(path)
    reader = PDF::Reader.new(path)
    reader.pages.map(&:text).join("\n")
  end

  def self.chunk_text(text)
    text.scan(/.{1,1000}/m)
  end

  def self.to_vector_string(array)
    "[#{array.join(",")}]"
  end
end
