/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class PlacementDossierItemCollectionTest {
    @isTest
    static void testCollectMostRecentDossierItemsByPlacementId() {
        Dossier_item_definition__c vendorPlacementDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Needed for vendor placements',
            Type__c = 'Dossier',
            Required_for_every__c = 'Placement'
        );
        
        Dossier_item_definition__c contractorPlacementDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Needed for contractor placements',
            Type__c = 'Dossier',
            Required_for_every__c = 'Placement'
        );

        Dossier_item_applicability__c vendorPlacementApplicability = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = vendorPlacementDefinition.Id,
            Dossier_item_definition__r = vendorPlacementDefinition,
            Applies_to__c = 'Vendor type',
            Vendor_type__c = 'Vendor',
            Is_active__c = true
        );
        
        Dossier_item_applicability__c contractorPlacementApplicability = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = contractorPlacementDefinition.Id,
            Dossier_item_definition__r = contractorPlacementDefinition,
            Applies_to__c = 'Vendor type',
            Vendor_type__c = 'Independent contractor',
            Is_active__c = true
        );
        
        Account vendorIC = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Vendor IC',
            Vendor_type__c = 'Independent contractor'
        );
        
        Account vendor = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Vendor',
            Vendor_type__c = 'Vendor'
        );
        
        Placement__c vendorPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor__c = vendor.Id,
            Vendor__r = vendor
        );
        
        Placement__c contractorPlacement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Vendor__c = vendorIC.Id,
            Vendor__r = vendorIC
        );
        
        DossierItemApplicabilitySelector dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImplMock(
            new List<Dossier_item_applicability__c>{vendorPlacementApplicability, contractorPlacementApplicability});
        PlacementSelectorImplMock placementSelectorMock = new PlacementSelectorImplMock(new List<Placement__c>{
            vendorPlacement, contractorPlacement});
        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>());
        DossierItemEligibilityService dossierItemEligibilityService = new DossierItemEligibilityService(
            dossierItemApplicabilitySelector,
            placementSelectorMock,
            new FormulaEvaluator(),
            DossierItemEligibilityService.EVALUATION_MODE.CREATION
        );
        PlacementDossierItemCollectionService placementDossierItemCollectionService = new PlacementDossierItemCollectionService(dossierItemSelectorMock, dossierItemEligibilityService);

        Test.startTest();
        Map<Id, List<Dossier_item__c>> result = placementDossierItemCollectionService.collectMostRecentDossierItemsByPlacementId(new List<Placement__c>{vendorPlacement, contractorPlacement});
        Test.stopTest();
        
        System.assertEquals(2, result.size());
        System.assertEquals(0, result.get(vendorPlacement.Id).size()); // There are no dossier items for vendor placement
        System.assertEquals(0, result.get(contractorPlacement.Id).size()); // There are no dossier items for contractor placement
    }

    @isTest
    static void testCollectMostRecentDossierItemsByPlacementIdWithDossierItems() {
        Dossier_item_definition__c vendorPlacementDefinition = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Needed for vendor placements',
            Type__c = 'Dossier',
            Required_for_every__c = 'Vendor'
        );

        Dossier_item_applicability__c vendorPlacementApplicability = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = vendorPlacementDefinition.Id,
            Dossier_item_definition__r = vendorPlacementDefinition,
            Applies_to__c = 'All',
            Is_active__c = true
        );
            
        Account customer = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Customer'
        );
        
        Dossier__c customerDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Name = 'Customer Dossier',
            Account__c = customer.Id,
            Account__r = customer
        );

        Account vendor = new Account(
            Id = fflib_IDGenerator.generate(Account.SObjectType),
            Name = 'Vendor'
        );

        Dossier__c vendorDossier = new Dossier__c(
            Id = fflib_IDGenerator.generate(Dossier__c.SObjectType),
            Name = 'Vendor Dossier',
            Account__c = vendor.Id,
            Account__r = vendor
        );
        
        System.Formula.recalculateFormulas(new List<Dossier__c>{customerDossier, vendorDossier});

        System.debug('customerDossier: ' + customerDossier.Related_entity_id__c);
        System.debug('vendorDossier: ' + vendorDossier.Related_entity_id__c);
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = customer.Id,
            Customer__r = customer,
            Vendor__c = vendor.Id,
            Vendor__r = vendor
        );

        Dossier_item__c customerDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_applicability__c = vendorPlacementApplicability.Id,
            Dossier_item_definition__c = vendorPlacementDefinition.Id,
            Dossier_item_definition__r = vendorPlacementDefinition,
            Dossier__c = customerDossier.Id,
            Dossier__r = customerDossier,
            Most_recent__c = true
        );

        Dossier_item__c vendorDossierItem = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_applicability__c = vendorPlacementApplicability.Id,
            Dossier_item_definition__c = vendorPlacementDefinition.Id,
            Dossier_item_definition__r = vendorPlacementDefinition,
            Dossier__c = vendorDossier.Id,
            Dossier__r = vendorDossier,
            Most_recent__c = true
        );
        
        DossierItemApplicabilitySelector dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImplMock(
            new List<Dossier_item_applicability__c>{vendorPlacementApplicability});
        PlacementSelectorImplMock placementSelectorMock = new PlacementSelectorImplMock(new List<Placement__c>{
            placement});
        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{customerDossierItem, vendorDossierItem});
        DossierItemEligibilityService dossierItemEligibilityService = new DossierItemEligibilityService(
            dossierItemApplicabilitySelector,
            placementSelectorMock,
            new FormulaEvaluator(),
            DossierItemEligibilityService.EVALUATION_MODE.CREATION
        );

        PlacementDossierItemCollectionService placementDossierItemCollectionService = new PlacementDossierItemCollectionService(dossierItemSelectorMock, dossierItemEligibilityService);

        Test.startTest();
        Map<Id, List<Dossier_item__c>> result = placementDossierItemCollectionService.collectMostRecentDossierItemsByPlacementId(new List<Placement__c>{placement});
        Test.stopTest();
        
        System.debug(result);
        System.assertEquals(1, result.size());
        System.assertEquals(1, result.get(placement.Id).size());
        System.assertEquals(vendorDossierItem.Id, result.get(placement.Id).get(0).Id);
    }

    @isTest
    static void testNoApplicabilities() {
        Placement__c placement = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType)
        );

        DossierItemApplicabilitySelector dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImplMock(
            new List<Dossier_item_applicability__c>());
        PlacementSelectorImplMock placementSelectorMock = new PlacementSelectorImplMock(new List<Placement__c>{placement});
        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>());
        DossierItemEligibilityService dossierItemEligibilityService = new DossierItemEligibilityService(
            dossierItemApplicabilitySelector,
            placementSelectorMock,
            new FormulaEvaluator(),
            DossierItemEligibilityService.EVALUATION_MODE.CREATION
        );
        PlacementDossierItemCollectionService placementDossierItemCollectionService = new PlacementDossierItemCollectionService(dossierItemSelectorMock, dossierItemEligibilityService);

        Test.startTest();
        Map<Id, List<Dossier_item__c>> result = placementDossierItemCollectionService.collectMostRecentDossierItemsByPlacementId(new List<Placement__c>{placement});
        Test.stopTest();

        System.assertEquals(1, result.size());
        System.assertEquals(0, result.get(placement.Id).size());
    }

    @isTest
    static void testMatchDossierItemsForApplicability() {
        Placement__c placement1 = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
            Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
            Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Margin_only_vendor__c = fflib_IDGenerator.generate(Account.SObjectType)
        );

        Placement__c placement2 = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = fflib_IDGenerator.generate(Account.SObjectType),
            Vendor__c = fflib_IDGenerator.generate(Account.SObjectType),
            Broker__c = fflib_IDGenerator.generate(Account.SObjectType),
            Professional__c = fflib_IDGenerator.generate(Contact.SObjectType),
            Margin_only_vendor__c = fflib_IDGenerator.generate(Account.SObjectType)
        );
        
        Dossier_item_definition__c dossierItemDefinitionVendor = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Vendor'
        );

        Dossier_item_definition__c dossierItemDefinitionProfessional = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Professional'
        );

        Dossier_item_definition__c dossierItemDefinitionCustomer = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Customer'
        );

        Dossier_item_definition__c dossierItemDefinitionPlacement = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Placement'
        );
        

        Dossier_item_applicability__c dossierItemApplicabilityVendor = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionVendor.Id,
            Dossier_item_definition__r = dossierItemDefinitionVendor,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        Dossier_item_applicability__c dossierItemApplicabilityProfessional = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionProfessional.Id,
            Dossier_item_definition__r = dossierItemDefinitionProfessional,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        Dossier_item_applicability__c dossierItemApplicabilityCustomer = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionCustomer.Id,
            Dossier_item_definition__r = dossierItemDefinitionCustomer,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        Dossier_item_applicability__c dossierItemApplicabilityPlacement = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionPlacement.Id,
            Dossier_item_definition__r = dossierItemDefinitionPlacement,
            Applies_to__c = 'All',
            Is_active__c = true
        );

        Dossier_item__c p1Vendor = new Dossier_item__c(Id = fflib_IDGenerator.generate(
            Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionVendor.Id,
            Dossier_item_definition__r = dossierItemDefinitionVendor,
            Most_recent__c = true
        );
        Dossier_item__c p2Vendor = new Dossier_item__c(Id = fflib_IDGenerator.generate(
            Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionVendor.Id,
            Dossier_item_definition__r = dossierItemDefinitionVendor,
            Most_recent__c = true
        );
        
        Dossier_item__c p1Professional = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), 
            Dossier_item_definition__c = dossierItemDefinitionProfessional.Id,
            Dossier_item_definition__r = dossierItemDefinitionProfessional,
            Most_recent__c = true
        );
        
        Dossier_item__c p2Professional = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionProfessional.Id,
            Dossier_item_definition__r = dossierItemDefinitionProfessional,
            Most_recent__c = true
        );
        
        Dossier_item__c p1Customer = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionCustomer.Id,
            Dossier_item_definition__r = dossierItemDefinitionCustomer,
            Most_recent__c = true
        );
        
        Dossier_item__c p2Customer = new Dossier_item__c(Id = fflib_IDGenerator.generate(
            Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionCustomer.Id,
            Dossier_item_definition__r = dossierItemDefinitionCustomer,
            Most_recent__c = true
        );
        
        Dossier_item__c p1Placement = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionPlacement.Id,
            Dossier_item_definition__r = dossierItemDefinitionPlacement,
            Most_recent__c = true
        );
        
        Dossier_item__c p2Placement = new Dossier_item__c(
            Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionPlacement.Id,
            Dossier_item_definition__r = dossierItemDefinitionPlacement,
            Most_recent__c = true
        );

        Map<Id, Set<Dossier_item_applicability__c>> applicabilitiesByPlacementId = new Map<Id, Set<Dossier_item_applicability__c>>{
            placement1.Id => new Set<Dossier_item_applicability__c>{
                dossierItemApplicabilityVendor,
                dossierItemApplicabilityProfessional,
                dossierItemApplicabilityCustomer
            },
            placement2.Id => new Set<Dossier_item_applicability__c>{
                dossierItemApplicabilityVendor,
                dossierItemApplicabilityProfessional,
                dossierItemApplicabilityCustomer,
                dossierItemApplicabilityPlacement
            }
        };

        Map<String, Map<Id, List<Dossier_item__c>>> dossierItemsByRequiredForByEntity = new Map<String, Map<Id, List<Dossier_item__c>>>{
            'Vendor' => new Map<Id, List<Dossier_item__c>>{
                placement1.Vendor__c => new List<Dossier_item__c>{
                    p1Vendor
                },
                placement2.Vendor__c => new List<Dossier_item__c>{
                    p2Vendor
                }
            },
            'Professional' => new Map<Id, List<Dossier_item__c>>{
                placement1.Professional__c => new List<Dossier_item__c>{
                    p1Professional
                },
                placement2.Professional__c => new List<Dossier_item__c>{
                    p2Professional
                }
            },
            'Customer' => new Map<Id, List<Dossier_item__c>>{
                placement1.Customer__c => new List<Dossier_item__c>{
                    p1Customer
                },
                placement2.Customer__c => new List<Dossier_item__c>{    
                    p2Customer
                }
            },
            'Placement' => new Map<Id, List<Dossier_item__c>>{
                placement1.Id => new List<Dossier_item__c>{
                    p1Placement
                },
                placement2.Id => new List<Dossier_item__c>{
                    p2Placement
                }
            }
        };

       System.debug(dossierItemsByRequiredForByEntity);

       Map<Id, List<Dossier_item__c>> dossierItemsByPlacementId = new Map<Id, List<Dossier_item__c>>();

        PlacementDossierItemCollectionService placementDossierItemCollectionService = new PlacementDossierItemCollectionService();
        Id placementId = placement1.Id;
        Map<String, Id> roleToEntityId = PlacementDomain.getPlacementRelationMap(placement1);

        dossierItemsByPlacementId.put(placement1.Id, new List<Dossier_item__c>());
        dossierItemsByPlacementId.put(placement2.Id, new List<Dossier_item__c>());

        placementDossierItemCollectionService.matchDossierItemsToPlacements(
            new List<Placement__c>{placement1, placement2},
            applicabilitiesByPlacementId,
            dossierItemsByRequiredForByEntity,
            dossierItemsByPlacementId
        );

        System.debug(dossierItemsByPlacementId);
        System.assertEquals(3, dossierItemsByPlacementId.get(placement1.Id).size());
        Set<Id> expectedPlacement1DossierItemIds = new Set<Id>{p1Vendor.Id, p1Professional.Id, p1Customer.Id};

        for (Dossier_item__c dossierItem : dossierItemsByPlacementId.get(placement1.Id)) {
            System.assert(expectedPlacement1DossierItemIds.contains(dossierItem.Id));
        }


        System.assertEquals(4, dossierItemsByPlacementId.get(placement2.Id).size());
        Set<Id> expectedPlacement2DossierItemIds = new Set<Id>{p2Vendor.Id, p2Professional.Id, p2Customer.Id, p2Placement.Id};

        for (Dossier_item__c dossierItem : dossierItemsByPlacementId.get(placement2.Id)) {
            System.assert(expectedPlacement2DossierItemIds.contains(dossierItem.Id));
        }
    }

    @isTest
    static void testGroupDossierItemsByRequiredForAndEntity() {
        Dossier_item_definition__c dossierItemDefinitionVendor = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Vendor'
        );

        Dossier_item_definition__c dossierItemDefinitionProfessional = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Professional'
        );

        Dossier_item_definition__c dossierItemDefinitionCustomer = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Customer'
        );

        Dossier_item_definition__c dossierItemDefinitionPlacement = new Dossier_item_definition__c(
            Id = fflib_IDGenerator.generate(Dossier_item_definition__c.SObjectType),
            Name = 'Dossier Item Definition',
            Type__c = 'Dossier',
            Required_for_every__c = 'Placement'
        );

        Dossier_item_applicability__c dossierItemApplicabilityVendor = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionVendor.Id,
            Dossier_item_definition__r = dossierItemDefinitionVendor,
            Applies_to__c = 'All'
        );

        Dossier_item_applicability__c dossierItemApplicabilityProfessional = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionProfessional.Id,
            Dossier_item_definition__r = dossierItemDefinitionProfessional,
            Applies_to__c = 'All'
        );
    
        Dossier_item_applicability__c dossierItemApplicabilityCustomer = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionCustomer.Id,
            Dossier_item_definition__r = dossierItemDefinitionCustomer,
            Applies_to__c = 'All'
        );
        
        Dossier_item_applicability__c dossierItemApplicabilityPlacement = new Dossier_item_applicability__c(
            Id = fflib_IDGenerator.generate(Dossier_item_applicability__c.SObjectType),
            Dossier_item_definition__c = dossierItemDefinitionPlacement.Id,
            Dossier_item_definition__r = dossierItemDefinitionPlacement,
            Applies_to__c = 'All'
        );
        
        Account customer1 = new Account(Id = fflib_IDGenerator.generate(Account.SObjectType), Name = 'Customer 1');
        Dossier__c customerDossier1 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Customer Dossier 1', Account__c = customer1.Id, Account__r = customer1);
        Account customer2 = new Account(Id = fflib_IDGenerator.generate(Account.SObjectType), Name = 'Customer 2');
        Dossier__c customerDossier2 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Customer Dossier 2', Account__c = customer2.Id, Account__r = customer2);
        Account vendor1 = new Account(Id = fflib_IDGenerator.generate(Account.SObjectType), Name = 'Vendor 1');
        Dossier__c vendorDossier1 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Vendor Dossier 1', Account__c = vendor1.Id, Account__r = vendor1);
        Account vendor2 = new Account(Id = fflib_IDGenerator.generate(Account.SObjectType), Name = 'Vendor 2');
        Dossier__c vendorDossier2 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Vendor Dossier 2', Account__c = vendor2.Id, Account__r = vendor2);
        Contact professional1 = new Contact(Id = fflib_IDGenerator.generate(Contact.SObjectType), FirstName = 'Professional 1');
        Dossier__c professionalDossier1 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Professional Dossier 1', Professional__c = professional1.Id, Professional__r = professional1);
        Contact professional2 = new Contact(Id = fflib_IDGenerator.generate(Contact.SObjectType), FirstName = 'Professional 2');
        Dossier__c professionalDossier2 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Professional Dossier 2', Professional__c = professional2.Id, Professional__r = professional2);

        Placement__c placement1 = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = customer1.Id,
            Vendor__c = vendor1.Id,
            Professional__c = professional1.Id
        );

        Dossier__c placementDossier1 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Placement Dossier 1', NPlacement__c = placement1.Id, NPlacement__r = placement1);

        Placement__c placement2 = new Placement__c(
            Id = fflib_IDGenerator.generate(Placement__c.SObjectType),
            Customer__c = customer2.Id,
            Vendor__c = vendor2.Id,
            Professional__c = professional2.Id
        );

        Dossier__c placementDossier2 = new Dossier__c(Id = fflib_IDGenerator.generate(Dossier__c.SObjectType), Name = 'Placement Dossier 2', NPlacement__c = placement2.Id, NPlacement__r = placement2);

        System.Formula.recalculateFormulas(new List<Dossier__c>{customerDossier1, customerDossier2, vendorDossier1, vendorDossier2, professionalDossier1, professionalDossier2, placementDossier1, placementDossier2});

        Dossier_item__c p1Vendor = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = vendorDossier1.Id, Dossier__r = vendorDossier1, 
        Dossier_item_definition__c = dossierItemDefinitionVendor.Id, Dossier_item_definition__r = dossierItemDefinitionVendor, Most_recent__c = true);
        Dossier_item__c p2Vendor = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = vendorDossier2.Id, Dossier__r = vendorDossier2, 
        Dossier_item_definition__c = dossierItemDefinitionVendor.Id, Dossier_item_definition__r = dossierItemDefinitionVendor, Most_recent__c = true);
        Dossier_item__c p1Professional = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = professionalDossier1.Id, Dossier__r = professionalDossier1,
        Dossier_item_definition__c = dossierItemDefinitionProfessional.Id, Dossier_item_definition__r = dossierItemDefinitionProfessional, Most_recent__c = true);
        Dossier_item__c p2Professional = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = professionalDossier2.Id, Dossier__r = professionalDossier2,
        Dossier_item_definition__c = dossierItemDefinitionProfessional.Id, Dossier_item_definition__r = dossierItemDefinitionProfessional, Most_recent__c = true);
        Dossier_item__c p1Customer = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = customerDossier1.Id, Dossier__r = customerDossier1,
        Dossier_item_definition__c = dossierItemDefinitionCustomer.Id, Dossier_item_definition__r = dossierItemDefinitionCustomer, Most_recent__c = true);
        Dossier_item__c p2Customer = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = customerDossier2.Id, Dossier__r = customerDossier2,
        Dossier_item_definition__c = dossierItemDefinitionCustomer.Id, Dossier_item_definition__r = dossierItemDefinitionCustomer, Most_recent__c = true);
        Dossier_item__c p1Placement = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = placementDossier1.Id, Dossier__r = placementDossier1,
        Dossier_item_definition__c = dossierItemDefinitionPlacement.Id, Dossier_item_definition__r = dossierItemDefinitionPlacement, Most_recent__c = true);
        Dossier_item__c p2Placement = new Dossier_item__c(Id = fflib_IDGenerator.generate(Dossier_item__c.SObjectType), Dossier__c = placementDossier2.Id, Dossier__r = placementDossier2,
        Dossier_item_definition__c = dossierItemDefinitionPlacement.Id, Dossier_item_definition__r = dossierItemDefinitionPlacement, Most_recent__c = true);

        DossierItemApplicabilitySelector dossierItemApplicabilitySelector = new DossierItemApplicabilitySelectorImplMock(
            new List<Dossier_item_applicability__c>{dossierItemApplicabilityVendor, dossierItemApplicabilityProfessional, dossierItemApplicabilityCustomer, dossierItemApplicabilityPlacement}
        );
        PlacementSelectorImplMock placementSelectorMock = new PlacementSelectorImplMock(new List<Placement__c>{placement1, placement2});
        DossierItemSelectorImplMock dossierItemSelectorMock = new DossierItemSelectorImplMock(new List<Dossier_item__c>{p1Vendor, p2Vendor, p1Professional, p2Professional, p1Customer, p2Customer, p1Placement, p2Placement});
        DossierItemEligibilityService dossierItemEligibilityService = new DossierItemEligibilityService(
            dossierItemApplicabilitySelector,
            placementSelectorMock,
            new FormulaEvaluator(),
            DossierItemEligibilityService.EVALUATION_MODE.CREATION
        );
        PlacementDossierItemCollectionService placementDossierItemCollectionService = new PlacementDossierItemCollectionService(dossierItemSelectorMock, dossierItemEligibilityService);

        Test.startTest();
        Map<String, Map<Id, List<Dossier_item__c>>> result = placementDossierItemCollectionService.groupDossierItemsByRequiredForAndEntity(new List<Placement__c>{placement1, placement2});
        Test.stopTest();

        System.assertEquals(4, result.size(), 'There should be 4 required for groups');
        System.assertEquals(2, result.get('Vendor').size(), 'There should be 2 vendor items');
        System.assertEquals(2, result.get('Professional').size(), 'There should be 2 professional items');
        System.assertEquals(2, result.get('Customer').size(), 'There should be 2 customer items');
        System.assertEquals(2, result.get('Placement').size(), 'There should be 2 placement items');

        Set<Id> expectedVendorIds = new Set<Id>{p1Vendor.Id, p2Vendor.Id};
        for (Dossier_item__c dossierItem : result.get('Vendor').get(vendor1.Id)) {
            System.assert(expectedVendorIds.contains(dossierItem.Id), 'Vendor item ' + dossierItem.Id + ' should be in the vendor group');
        }
        Set<Id> expectedProfessionalIds = new Set<Id>{p1Professional.Id, p2Professional.Id};
        for (Dossier_item__c dossierItem : result.get('Professional').get(professional1.Id)) {
            System.assert(expectedProfessionalIds.contains(dossierItem.Id), 'Professional item ' + dossierItem.Id + ' should be in the professional group');
        }
        Set<Id> expectedCustomerIds = new Set<Id>{p1Customer.Id, p2Customer.Id};
        for (Dossier_item__c dossierItem : result.get('Customer').get(customer1.Id)) {
            System.assert(expectedCustomerIds.contains(dossierItem.Id), 'Customer item ' + dossierItem.Id + ' should be in the customer group');
        }
        Set<Id> expectedPlacementIds = new Set<Id>{p1Placement.Id, p2Placement.Id};
        for (Dossier_item__c dossierItem : result.get('Placement').get(placement1.Id)) {
            System.assert(expectedPlacementIds.contains(dossierItem.Id), 'Placement item ' + dossierItem.Id + ' should be in the placement group');
        }
    }
}