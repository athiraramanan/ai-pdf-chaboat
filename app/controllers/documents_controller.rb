class DocumentsController < ApplicationController
  def new
  end

  def create
    return redirect_to new_document_path, alert: "Please upload a file." unless params[:file]

    document = PdfIngestionService.process(params[:file])
    
    redirect_to chats_path(document_id: document.id),
                notice: "Document uploaded successfully."
  rescue => e
    redirect_to new_document_path, alert: "Upload failed: #{e.message}"
  end
end
