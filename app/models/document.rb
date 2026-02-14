class Document < ApplicationRecord
  has_one_attached :pdf
  has_many :document_chunks, dependent: :destroy
end
