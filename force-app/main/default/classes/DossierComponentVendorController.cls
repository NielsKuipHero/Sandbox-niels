public without sharing class DossierComponentVendorController {
	public class VendorDossierItemsWrapper {
		@AuraEnabled public List<Dossier_item__c> itemsForVendor;
		@AuraEnabled public List<DossierItemWrapper> placementsForVendor;
		@AuraEnabled public List<DossierItemWrapper> professionalsForVendor;
	}

	public class DossierItemWrapper {
		@AuraEnabled public String itemId;
		@AuraEnabled public String itemName;
		@AuraEnabled public String relatedName;
		@AuraEnabled public List<Dossier_item__c> items;

		public DossierItemWrapper() {
			this.items = new List<Dossier_item__c>();
		}

		public DossierItemWrapper(String itemId, String itemName, String relatedName) {
			this();
			this.itemId = itemId;
			this.itemName = itemName;
			this.relatedName = relatedName;
		}

		public DossierItemWrapper(String itemId, String itemName) {
			this();
			this.itemId = itemId;
			this.itemName = itemName;
		}

		public void addItem(Dossier_item__c item) {
			this.items.add(item);
		}
	}

	@AuraEnabled(cacheable=true)
	public static VendorDossierItemsWrapper getDossierItems() {
		DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();

        List<Dossier_item__c> dossierItems = dossierItemSelector.getAccessibleMostRecentNonCancelledDossierItems();

		return getWrapper(dossierItems);
	}

	@TestVisible
	private static VendorDossierItemsWrapper getWrapper(List<Dossier_item__c> dossierItems) {
		VendorDossierItemsWrapper result = new VendorDossierItemsWrapper();

		Map<Id, DossierItemWrapper> placementWrappersMap = new Map<Id, DossierItemWrapper>();
		Map<Id, DossierItemWrapper> professionalWrappersMap = new Map<Id, DossierItemWrapper>();
		List<Dossier_item__c> itemsForVendor = new List<Dossier_item__c>();

		for (Dossier_item__c item : dossierItems) {
			DossierConstants.REQUIRED_FOR requiredFor = DossierConstants.REQUIRED_FOR_MAP.get(item.Dossier_item_definition__r.Required_for_every__c);

			if (requiredFor == DossierConstants.REQUIRED_FOR.VENDOR) {
				itemsForVendor.add(item);
			} else if (requiredFor == DossierConstants.REQUIRED_FOR.PLACEMENT) {
				String placementId = item.Dossier__r?.NPlacement__c;
				String placementName = item.Dossier__r?.NPlacement__r?.Display_name__c;
				String professionalName = item.Dossier__r?.NPlacement__r?.Professional__r?.Name;

				if(!placementWrappersMap.containsKey(placementId)) {
					placementWrappersMap.put(placementId, new DossierItemWrapper(placementId, placementName, professionalName));
				}
				DossierItemWrapper wrapper = placementWrappersMap.get(placementId);
				wrapper.addItem(item);
			} else if (requiredFor == DossierConstants.REQUIRED_FOR.PROFESSIONAL) {
				String professionalId = item.Dossier__r?.Professional__c;
				String professionalName = item.Dossier__r?.Professional__r?.Name;

				if(!professionalWrappersMap.containsKey(professionalId)) {
					professionalWrappersMap.put(professionalId, new DossierItemWrapper(professionalId, professionalName));
				}
				DossierItemWrapper wrapper = professionalWrappersMap.get(professionalId);
				wrapper.addItem(item);
			}
		}

		result.itemsForVendor = itemsForVendor;
		result.placementsForVendor = placementWrappersMap.values();
		result.professionalsForVendor = professionalWrappersMap.values();
		return result;
	}

	@AuraEnabled
    public static void setStatusToCancelled(Id recordId) { // Used to return string?
        DossierItemSelector dossierItemSelector = SelectorManager.getInstance().getDossierItemSelector();
        Dossier_item__c updatedDossierItem = new Dossier_item__c(Id = recordId, Status__c = DossierDomain.getStatusString(DossierConstants.STATUS.CANCELLED));
        try {
            dossierItemSelector.updateDossierItems(new List<Dossier_item__c>{updatedDossierItem});
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

	@AuraEnabled(cacheable=true)
    public static Map<Id, List<ContentDocumentService.FileInfo>> getFileInfoForRecords(List<Id> recordIds) {
        Map<Id, Map<Id, ContentDocumentService.FileInfo>> fileInfo = ContentDocumentService.getDownloadFileInfoForRecords(recordIds);
      
        Map<Id, List<ContentDocumentService.FileInfo>> wrapper = new Map<Id, List<ContentDocumentService.FileInfo>>();
        for(Id recordId : fileInfo.keySet()) {
            wrapper.put(recordId, fileInfo.get(recordId).values());
        }
        return wrapper;
    }

	@AuraEnabled
    public static void submitDossierItem(Id dossierItemId) {
        DossierItemApprovalService dossierItemApprovalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
        dossierItemApprovalService.submitDossierItem(dossierItemId);
    }

    @AuraEnabled
    public static void recallDossierItem(Id dossierItemId) {
        DossierItemApprovalService dossierItemApprovalService = DossierItemServiceManager.getInstance().getDossierItemApprovalService();
        dossierItemApprovalService.recallDossierItem(dossierItemId);
    }
}