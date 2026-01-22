class DocumentModel {
  final String documentType;
  final String fileUrl;

  DocumentModel({
    required this.documentType,
    required this.fileUrl,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      documentType: json['document_type'] ?? '',
      fileUrl: json['file_url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'document_type': documentType,
      'file_url': fileUrl,
    };
  }
}
