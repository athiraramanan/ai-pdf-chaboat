class DocumentsController < ApplicationController
  def new
  end

  def create
    document = PdfIngestionService.process(params[:file])
    redirect_to chats_path(document_id: document.id)
  end
end
