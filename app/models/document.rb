class Document < ApplicationRecord
  has_one_attached :pdf
  has_many :document_chunks, dependent: :destroy
  has_many :extracted_tables, dependent: :destroy
end
