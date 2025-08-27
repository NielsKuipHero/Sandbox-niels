import { LightningElement, api, wire, track } from 'lwc';
import userId from '@salesforce/user/Id';
import uploadChunkedFile from '@salesforce/apex/FileUploadController.uploadChunkedFile';
import deleteFile from '@salesforce/apex/FileUploadController.deleteFile';
import { loadStyle } from 'lightning/platformResourceLoader';
import styles from '@salesforce/resourceUrl/FileUploadStyling';
import globalStyles from '@salesforce/resourceUrl/globalStyles';
import FilePreviewModal from 'c/filePreviewModal';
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

export default class FileUpload extends LightningElement {
	@api allowUpload;
	@api allowDelete;
	@api recordId;
	@api allowPreview;
	@api columns;
	@api acceptedFileTypes;
	@api fileTypes;
	@track files = [];
	labels = labels;
	errors = errors;
	deletingFiles = [];
	
	constructor() {
		super();
		
		Promise.all([
			loadStyle(this, styles),
			loadStyle(this, globalStyles)
		]);
	}

	_filesInput;
    @api get filesInput() {
        return this._filesInput;
    }
    set filesInput(val) {
        try {
            if (val) {
                // Only show files that are not being deleted
                const filesWithState = val
                    .filter(f => !this.deletingFiles.includes(f.ContentDocumentId))
                    .map(f => ({
                        ...f,
                        allowDelete: f.CreatedById === userId,
                        uploaded: true,
                        fileName: f.Title,
                        fileContainerClasses: 'file-container uploaded'
                    }));

                this.files = filesWithState;
            }
        } catch (e) {
            console.error(e);
        }
    }

	handleInputFileChange(event) {
		const files = event.target.files;

		if(files.length > 0) {
			// console.log('files', files);

			for (let i = 0; i < files.length; i++) {
				this.files.push({
					file: files[i],
					fileName: files[i].name,
					ContentDocumentId: null,
					uploaded: false,
					uploading: false,
					fileContainerClasses: 'file-container uploading',
					progress: 0,
					progressWidthStyle: 'width: 0%',
					current: 0,
					total: 0,
					error: null,
					allowDelete: true
				});
			}
		}

		this.prepareUploadFiles();
	}

	prepareUploadFiles() {
		// Process all unprocessed files in parallel
		this.files.forEach((f) => {
			if(this.isFileProcessed(f) === false) {
				f.uploading = true;
				
				const file = f.file;

				if(file.size > 4000000) {
					f.error = this.errors.maximumFileSize + ' 4 MB';
					f.uploading = false;
					return;
				}

				const reader = new FileReader();

				reader.onload = () => {
					let fileContents = reader.result;
					let base64Mark = 'base64,';
					let dataStart = fileContents.indexOf(base64Mark) + base64Mark.length;
					fileContents = fileContents.substring(dataStart);
					f.total = fileContents.length;
					this.upload(file, fileContents, f);
				};

				reader.readAsDataURL(file);
			}
		});
	}

	upload(file, fileContents, fileObj) {
		if (fileContents.length > MAX_FILE_SIZE) {
			fileObj.error = this.errors.fileIsTooLarge;
			fileObj.uploading = false;
		} else {
			const fromIndex = 0;
			const toIndex = Math.min(fileContents.length, fromIndex + CHUNK_SIZE);
			this.uploadChunk(file, fileContents, fromIndex, toIndex, null, fileObj);
		}
	}
 
	async uploadChunk(file, fileContents, fromIndex, toIndex, cvId, fileObj) {
		const chunk = fileContents.substring(fromIndex, toIndex);
		console.log('OLD chunk', chunk);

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
		fileObj.progress = ((fileObj.current / fileObj.total) * 100);
		fileObj.progressWidthStyle = `width: ${fileObj.progress}%`;
	}

	handleFileComplete(fileObj) {
		let tempFiles = [...this.files];
		const fileIndex = tempFiles.findIndex(f => f.fileName === fileObj.fileName && f.ContentDocumentId === null);

		if (fileIndex !== -1) {
			tempFiles[fileIndex] = {
				...tempFiles[fileIndex],
				ContentDocumentId: fileObj.ContentDocumentId
			};
		}
		
		this.files = [...tempFiles];

		// console.log('this.files', JSON.stringify(this.files, null, 2));
		
		this.dispatchEvent(new CustomEvent('fileadded', {
			detail: {
				recordId: this.recordId
			}
		}));
	}

	isFileProcessed(f) {
		if(f.uploaded === true || f.uploading === true || f.error) {
			return true;
		} else {
			return false;
		}
	}

	previewFileHandler(e) {
		FilePreviewModal.open({
			size: 'medium',
			description: '',
			recordId: this.recordId,
			selectedFile: e.target.dataset.documentId,
		})
		.then((result) => {
			if(result === 'Close') {
				// console.log('Modal closes');
			}
		})
		.catch(error => {
			console.error('Error: ', JSON.stringify(error, null, 2));
		});
	}

	deleteFileHandler(e) {
		const ContentDocumentId = e.target.dataset.contentId;
		const fileToDelete = this.files.find((f) => f.ContentDocumentId === ContentDocumentId);
		if (!fileToDelete || this.deletingFiles.includes(ContentDocumentId)) {
			return;
		}

		// Add to deletingFiles set and remove from UI immediately
		this.deletingFiles.push(ContentDocumentId);
		this.files = this.files.filter(f => f.ContentDocumentId !== ContentDocumentId);

		deleteFile({
			contentId: ContentDocumentId
		})
		.then(result => {
			this.deletingFiles = this.deletingFiles.filter(id => id !== ContentDocumentId);
			this.dispatchEvent(new CustomEvent('filedeleted', {
				detail: {
					recordId: this.recordId,
					filesCount: this.files.length
				}
			}));
		})
		.catch(error => {
			this.deletingFiles = this.deletingFiles.filter(id => id !== ContentDocumentId);
		});
	}
}