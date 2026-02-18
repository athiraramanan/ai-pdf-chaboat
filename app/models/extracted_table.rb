class ExtractedTable < ApplicationRecord
  belongs_to :document
  has_many :extracted_rows, dependent: :destroy
end