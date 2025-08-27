public with sharing class FileUploadController {
	@AuraEnabled
	public static ContentVersion uploadChunkedFile(Id recordId, String fileName, String fileContent, String contentVersionId) {
		return ContentDocumentService.uploadChunkedFile(recordId, fileName, fileContent, contentVersionId);
	}

	@AuraEnabled
	public static void deleteFile(Id contentId) {
		ContentDocumentService.deleteFile(contentId);
	}
	
	@AuraEnabled
	public static List<Map<String, Object>> getFilesForObject(Id recordId) {
		Map<Id, ContentDocumentService.FileInfo> fileInfo = ContentDocumentService.getBasicFileInfoForRecord(recordId);
		List<Map<String, Object>> wrapper = new List<Map<String, Object>>();

		for(Id fileId : fileInfo.keySet()) {
			Map<String, Object> fileMap = new Map<String, Object>();
			ContentDocumentService.FileInfo file = fileInfo.get(fileId);

			fileMap.put('ContentDocumentId', file.contentDocumentId);
			fileMap.put('Title', file.title);

			wrapper.add(fileMap);
		}

		return wrapper;
	}

	@AuraEnabled(cacheable=true)
	public static Map<Id, List<Map<String, Object>>> getFilesForMultipleObjects(List<Id> recordIds) {
		Map<Id, Map<Id, ContentDocumentService.FileInfo>> fileInfo = ContentDocumentService.getBasicFileInfoForRecords(recordIds);
		Map<Id, List<Map<String, Object>>> wrapper = new Map<Id, List<Map<String, Object>>>();

		for(Id recordId : fileInfo.keySet()) {
			wrapper.put(recordId, new List<Map<String, Object>>());
			for(Id fileId : fileInfo.get(recordId).keySet()) {
				ContentDocumentService.FileInfo file = fileInfo.get(recordId).get(fileId);

				Map<String, Object> fileMap = new Map<String, Object>();
				fileMap.put('ContentDocumentId', file.contentDocumentId);
				fileMap.put('Title', file.title);
				fileMap.put('CreatedById', file.createdById);

				wrapper.get(recordId).add(fileMap);
			}
		}

		return wrapper;
	}
}