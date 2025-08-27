import { LightningElement, api, wire, track } from 'lwc';
import userId from '@salesforce/user/Id';
import uploadChunkedFile from '@salesforce/apex/FileUploadController.uploadChunkedFile';
// import getFilesForObject from '@salesforce/apex/FileUploadController.getFilesForObject';
import { loadStyle } from 'lightning/platformResourceLoader';
import styles from '@salesforce/resourceUrl/FileUploadStyling';
import globalStyles from '@salesforce/resourceUrl/globalStyles';
import EventBus from 'c/eventBus';
const MAX_FILE_SIZE = 6000000;
const CHUNK_SIZE = 750000;

import DeleteFileLabel from '@salesforce/label/c.Delete_file';
import FileIsTooLargeLabel from '@salesforce/label/c.File_is_too_large';
import MaximumFileSizeLabel from '@salesforce/label/c.Maximum_file_size_is';
import PreviewLabel from '@salesforce/label/c.Preview';

const labels = {
	deleteFile: DeleteFileLabel,
	preview: PreviewLabel
};

const errors = {
	fileIsTooLarge: FileIsTooLargeLabel,
	maximumFileSize: MaximumFileSizeLabel
};

export default class FileUploadNew extends LightningElement {
	@api allowUpload;
	@api allowDelete;
	@api recordId;
	@api allowPreview;
	@api columns;
	@api acceptedFileTypes;
	@api fileTypes;
	@api variant;
	
	@track files = [];
	labels = labels;
	errors = errors;
	
	variantNormal = false;
	variantMinimal = false;
	variantListOnly = false;

	activeUploads = 0;
	
	constructor() {
		super();
		
		Promise.all([
			loadStyle(this, styles),
			loadStyle(this, globalStyles)
		]);
	}

	connectedCallback() {
		if (this.variant === 'minimal') {
			this.variantMinimal = true;
		} else {
			this.variantNormal = true;
		}
	}

	_filesInput;
    @api get filesInput() {
        return this._filesInput;
    }
    set filesInput(val) {
		// console.log('setting stuff');
		// console.log('val in fileUpload.js');
		// console.log(JSON.stringify(val, null, 2));
		// console.log('val type:', typeof val);
		// console.log('--------------------------------------------------------------------');

		try {
			let parsedVal = val;
			
			if (typeof val === 'string') {
				parsedVal = JSON.parse(val);
			}

			// console.log('parsedVal', JSON.stringify(parsedVal, null, 2));
			
			if(parsedVal) {
				let files = parsedVal.map((f) => {
					return {
						...f,
						allowDelete: f.CreatedById === userId,
						uploaded: true,
						fileName: f.Title,
						ContentDocumentId: f.ContentDocumentId,
						spinner: false,
						fileContainerClasses: 'file-container uploaded'
					};
				});
	
				this.files = [...files];

				// console.log('this.files per dossier item', JSON.stringify(this.files, null, 2));
			}
		} catch (e) {
			console.error(e);
		}
    }

	handleInputFileChange(event) {
		const files = event.target.files;
		
		if (files.length === 0) return;
		
		this.activeUploads += files.length;
		
		// Process each file
		Array.from(files).forEach(file => {
			const fileObj = {
				file: file,
				fileName: file.name,
				ContentDocumentId: null,
				uploaded: false,
				uploading: false,
				fileContainerClasses: 'file-container uploading',
				progress: 0,
				progressWidthStyle: 'width: 0%',
				current: 0,
				total: file.size,
				error: null,
				allowDelete: true,
				recordId: this.recordId
			};
			
			this.files.push(fileObj);
			
			// Dispatch initial progress event
			this.dispatchFileProgressEvent(fileObj, 0);
		});
		
		this.prepareUploadFiles();
	}

	prepareUploadFiles() {
		// Process all unprocessed files
		this.files.forEach(fileObj => {
			if (this.isFileProcessed(fileObj)) return;
			
			fileObj.uploading = true;
			const file = fileObj.file;
			
			// Check file size
			if (file.size > 4000000) {
				this.handleFileTooLarge(fileObj);
				return;
			}
			
			// Read file contents
			const reader = new FileReader();
			reader.onload = () => {
				let fileContents = reader.result;
				let base64Mark = 'base64,';
				let dataStart = fileContents.indexOf(base64Mark) + base64Mark.length;
				fileContents = fileContents.substring(dataStart);
				fileObj.total = fileContents.length;
				this.upload(file, fileContents, fileObj);
			};
			
			reader.readAsDataURL(file);
		});
	}

	handleFileTooLarge(fileObj) {
		fileObj.error = this.errors.maximumFileSize + ' 4 MB';
		fileObj.uploading = false;
		this.activeUploads--;
		
		// Also publish via EventBus
		EventBus.publish('fileError', {
			recordId: this.recordId,
			fileName: fileObj.fileName,
			error: fileObj.error,
			fileObj: { ...fileObj }
		});
	}

	upload(file, fileContents, fileObj) {
		if (fileContents.length > MAX_FILE_SIZE) {
			fileObj.error = this.errors.fileIsTooLarge;
			fileObj.uploading = false;
			this.activeUploads--;
		} else {
			const fromIndex = 0;
			const toIndex = Math.min(fileContents.length, fromIndex + CHUNK_SIZE);
			this.uploadChunk(file, fileContents, fromIndex, toIndex, null, fileObj);
		}
	}
 
	async uploadChunk(file, fileContents, fromIndex, toIndex, cvId, fileObj) {
		const chunk = fileContents.substring(fromIndex, toIndex);
		console.log('NEW chunk', chunk);

		await uploadChunkedFile({ 
			recordId: this.recordId,
			fileName: file.name,
			fileContent: encodeURIComponent(chunk),
			contentVersionId: cvId
		})
		.then(result => {
			const contentVersion = result;
			fromIndex = toIndex;
			toIndex = Math.min(fileContents.length, fromIndex + CHUNK_SIZE);
			fileObj.current = toIndex;
			
			this.updateProgressBar(fileObj);
			
			if (fromIndex < toIndex) {
				this.uploadChunk(file, fileContents, fromIndex, toIndex, contentVersion.Id, fileObj);
			} else {
				fileObj.ContentDocumentId = contentVersion.ContentDocumentId;
				fileObj.uploaded = true;
				fileObj.uploading = false;
				fileObj.fileContainerClasses = 'file-container uploaded';
				this.handleFileComplete(fileObj);
			}
		})
		.catch(error => {
			if(error && error.body && error.body.message) {
				console.log(JSON.stringify(error.body.message, null, 2));
				fileObj.error = error.body.message;
				fileObj.uploading = false;
				
				this.handleFileComplete(fileObj);
			}
		});
	}

	updateProgressBar(fileObj) {
		fileObj.progress = Math.floor((fileObj.current / fileObj.total) * 100);
		fileObj.progressWidthStyle = `width: ${fileObj.progress}%`;
		
		// Dispatch progress event
		this.dispatchFileProgressEvent(fileObj);
	}

	handleFileComplete(fileObj) {
		this.activeUploads--;
		
		// Update file object
		const fileIndex = this.files.findIndex(f => 
			f.fileName === fileObj.fileName && !f.ContentDocumentId);
		
		if (fileIndex !== -1) {
			this.files[fileIndex] = {
				...this.files[fileIndex],
				ContentDocumentId: fileObj.ContentDocumentId,
				uploaded: true,
				uploading: false,
				fileContainerClasses: 'file-container uploaded'
			};
			
			// Force refresh
			this.files = [...this.files];
		}

		this.dispatchEvent(new CustomEvent('fileadded', {
			detail: {
				recordId: this.recordId,
				fileName: fileObj.fileName,
				ContentDocumentId: fileObj.ContentDocumentId
			}
		}));
		
		// Final progress event with 100%
		this.dispatchFileProgressEvent({
			...fileObj,
			progress: 100,
			current: fileObj.total,
			uploaded: true,
			uploading: false
		});
	}

	isFileProcessed(f) {
		if(f.uploaded === true || f.uploading === true || f.error) {
			return true;
		} else {
			return false;
		}
	}

	// Helper method to dispatch progress events
	dispatchFileProgressEvent(fileObj, progress = null) {
		const currentProgress = progress !== null ? progress : fileObj.progress;
		
		if(fileObj.uploaded === true) {
			// Publish via EventBus for fileUploadList to add the completed file
			EventBus.publish('fileUploaded', {
				recordId: this.recordId,
				fileName: fileObj.fileName,
				ContentDocumentId: fileObj.ContentDocumentId,
				uploaded: true,
				uploading: false,
				fileContainerClasses: 'file-container uploaded'
			});
		} else {
			EventBus.publish('fileProgress', {
				recordId: this.recordId,
				fileName: fileObj.fileName,
				progress: currentProgress,
				current: fileObj.current,
				total: fileObj.total,
				ContentDocumentId: fileObj.ContentDocumentId,
				uploading: !fileObj.uploaded,
				uploaded: fileObj.uploaded,
				fileObj: { ...fileObj }
			});
		}
	}

	get isUploading() {
		return this.activeUploads > 0;
	}
}