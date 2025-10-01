/*
Pre-requisites : 
    1. New licenses to be assigned:
       a) Assign ProductCatalogManagementAddOn or RevenueLifecycleManagementAddOn.
Steps:
    0. Deploy classes: EUSalesRLMSampleData and EUSalesRLMCreateSampleData
    1. Execute:
        EUSalesRLMCreateSampleData.createRecords();
*/

public without sharing class EUSalesRLMCreateSampleData {
    
    static Map<String, List<SObject>> objsMap = new Map<String, List<Sobject>>();
    static Map<String, String> PSMMap = new Map<String, String>();

    public static boolean createRecords() {
        createAttributePicklist();
        createAttributePicklistValue();
        createAttributeDefinition();
        createAttributeCategory();
        createAttributeCategoryAttribute();
        createUnitOfMeasureClass();
        createProductClassification();
        createProductClassificationAttr();
        createProduct2();
        createProductComponentGroup();
        createProductRelatedComponent();
        createProductSellingModel();
        createPricebookEntry();
        createProductCatalog();
        createProductCategory();
        createProductCategoryProduct();
        createProductAttributeDefinition();
        linkImages();
        return true;
    }

    static boolean createAttributePicklist() {
        List<SObject> attributePicklist = EUSalesRLMSampleData.getObjects('AttributePicklist');
        objsMap.put('AttributePicklist', attributePicklist);
        insert attributePicklist;
        return true;
    }
    
    static void createAttributePicklistValue() {
        List<SObject> attributePicklistValue = EUSalesRLMSampleData.getObjects('AttributePicklistValue');
        for (integer i = 0; i < attributePicklistValue.size(); i++) {
            if (attributePicklistValue[i].get('PicklistId') != null) {
                string picklistId = getIdFor((String)attributePicklistValue[i].get('PicklistId'), objsMap.get('AttributePicklist'));
                attributePicklistValue[i].put('PicklistId', picklistId);
            }
        }
        objsMap.put('AttributePicklistValue', attributePicklistValue);
        insert attributePicklistValue;
    }

    static void createAttributeDefinition() {
        List<SObject> attributeDefinition = EUSalesRLMSampleData.getObjects('AttributeDefinition');
        for (integer i = 0; i < attributeDefinition.size(); i++) {
            if (attributeDefinition[i].get('PicklistId') != null) {
                string picklistId = getIdFor((String)attributeDefinition[i].get('PicklistId'), objsMap.get('AttributePicklist'));
                attributeDefinition[i].put('PicklistId', picklistId);
            }
        }
        objsMap.put('AttributeDefinition', attributeDefinition);
        insert attributeDefinition;
    }

    static void createAttributeCategory() {
        List<SObject> attributeCategory = EUSalesRLMSampleData.getObjects('AttributeCategory');
        objsMap.put('AttributeCategory', attributeCategory);
        insert attributeCategory;
    }

    static void createAttributeCategoryAttribute() {
        List<SObject> attributeCategoryAttributes = EUSalesRLMSampleData.getObjects('AttributeCategoryAttribute');
        for (SObject attributeCategoryAttribute : attributeCategoryAttributes) {
            attributeCategoryAttribute.put('AttributeCategoryId', getIdFor((String)attributeCategoryAttribute.get('AttributeCategoryId'), objsMap.get('AttributeCategory')));
            attributeCategoryAttribute.put('AttributeDefinitionId', getIdFor((String)attributeCategoryAttribute.get('AttributeDefinitionId'), objsMap.get('AttributeDefinition')));
        }
        objsMap.put('AttributeCategoryAttribute', attributeCategoryAttributes);
        insert attributeCategoryAttributes;
    }

    static void createUnitOfMeasureClass() {
        // Fetch existing UnitOfMeasure records
        Map<String, SObject> existingRecordsMap = new Map<String, SObject>();
        for (SObject uom : [SELECT Id, Name, Code, Status FROM UnitOfMeasureClass WITH USER_MODE]) {
            existingRecordsMap.put((String) uom.get('Code'), uom);
        } 

        // Retrieve new objects
        List<SObject> unitOfMeasure = EUSalesRLMSampleData.getObjects('UnitOfMeasureClass');
        List<SObject> uniqueUnitOfMeasureClass = new List<SObject>();
        // Prepare a list for updating existing records
        List<SObject> recordsToUpdate = new List<SObject>();
        // Check for duplicates
        for (SObject unit : unitOfMeasure) {
            if (existingRecordsMap.containsKey((String) unit.get('Code'))) {
                recordsToUpdate.add(existingRecordsMap.get((String) unit.get('Code')));
            } else {  
                uniqueUnitOfMeasureClass.add(unit);
            }
        }
        // Insert only unique records
        if (!uniqueUnitOfMeasureClass.isEmpty()) {
            insert uniqueUnitOfMeasureClass;
            // Add newly inserted records to existingRecordsMap for update processing
            for (SObject unit : uniqueUnitOfMeasureClass) {
                existingRecordsMap.put((String) unit.get('Code'), unit);
                recordsToUpdate.add(unit);
            }
        }
        objsMap.put('UnitOfMeasureClass', recordsToUpdate);
        
        createUnitOfMeasure();
        
        // Set Status = 'Active' and default unit of measure for all records to update
        for (SObject unit : recordsToUpdate) {
            unit.put('Status', 'Active');
             for (SObject obj : objsMap.get('UnitOfMeasure')) {
                if ((String)unit.get('Id') == obj.get('UnitOfMeasureClassId')) {
                    unit.put('DefaultUnitOfMeasureId', obj.get('Id'));
                    break;
                }
            }
        }
        // Update all records (both newly inserted and existing ones)
        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
        // Store updated records in objsMap
        objsMap.put('UnitOfMeasureClass', recordsToUpdate);
    }

    static void createUnitOfMeasure() {
        // Fetch existing UnitOfMeasure records
        Map<String, SObject> existingRecordsMap = new Map<String, SObject>();
        for (SObject uom : [SELECT Id, UnitCode, Name, Type, UnitOfMeasureClassId, Status FROM UnitOfMeasure WITH USER_MODE]) {
            existingRecordsMap.put((String) uom.get('UnitCode'), uom);
        } 
        // Retrieve new objects
        List<SObject> unitOfMeasure = EUSalesRLMSampleData.getObjects('UnitOfMeasure');
        List<SObject> uniqueUnitOfMeasure = new List<SObject>();
        // Prepare a list for updating existing records
        List<SObject> recordsToUpdate = new List<SObject>();
        // Check for duplicates and set UnitOfMeasureClassId
        for (SObject unit : unitOfMeasure) {
            String code = (String) unit.get('UnitCode');
            String unitOfMeasureClassId = getIdFor((String)unit.get('UnitOfMeasureClassId'), objsMap.get('UnitOfMeasureClass'));
            if (existingRecordsMap.containsKey(code)) {
                // If it exists, update the existing record instead
                SObject existingUnit = existingRecordsMap.get(code);   
                existingUnit.put('Name', unit.get('Name'));
                existingUnit.put('UnitCode', unit.get('UnitCode'));
                existingUnit.put('Type', unit.get('Type'));
                existingUnit.put('UnitOfMeasureClassId',unitOfMeasureClassId);         
                recordsToUpdate.add(existingUnit);
            } else {
                // Add only unique records for insertion
                unit.put('UnitOfMeasureClassId', unitOfMeasureClassId);
                uniqueUnitOfMeasure.add(unit);
            }
        }
        // Insert only unique records
        if (!uniqueUnitOfMeasure.isEmpty()) {
            insert uniqueUnitOfMeasure;
            // Add newly inserted records to existingRecordsMap for update processing
            for (SObject unit : uniqueUnitOfMeasure) {
                existingRecordsMap.put((String) unit.get('UnitCode'), unit);
                recordsToUpdate.add(unit);
            }
        }
        // Set Status = 'Active' for all records to update
        for (SObject unit : recordsToUpdate) {
            unit.put('Status', 'Active');
        }
        // Update all records (both newly inserted and existing ones)
        if (!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
        // Store updated records in objsMap
        objsMap.put('UnitOfMeasure', recordsToUpdate);
    }

    static void createProductClassification() {
        List<SObject> productClassification = EUSalesRLMSampleData.getObjects('ProductClassification');
         objsMap.put('ProductClassification', productClassification);
        insert productClassification;
       
        List<SObject> childProductClassifications = EUSalesRLMSampleData.getObjects('ChildProductClassification');
        for (SObject childProductClassification : childProductClassifications) {
            childProductClassification.put('ParentProductClassificationId', getIdFor((String)childProductClassification.get('ParentProductClassificationId'), objsMap.get('ProductClassification')));
        }

        insert childProductClassifications;

        // Append child records to the original list
        productClassification.addAll(childProductClassifications);
        // Now put the full list into the map
        objsMap.put('ProductClassification', productClassification);

    }

    static void createProductClassificationAttr() {
        List<SObject> productClassificationAttrs = EUSalesRLMSampleData.getObjects('ProductClassificationAttr');
        for (SObject productClassificationAttr : productClassificationAttrs) {
            productClassificationAttr.put('AttributeCategoryId', getIdFor((String)productClassificationAttr.get('AttributeCategoryId'), objsMap.get('AttributeCategory')));
            productClassificationAttr.put('AttributeDefinitionId', getIdFor((String)productClassificationAttr.get('AttributeDefinitionId'), objsMap.get('AttributeDefinition')));
            productClassificationAttr.put('ProductClassificationId', getIdFor((String)productClassificationAttr.get('ProductClassificationId'), objsMap.get('ProductClassification')));
        }
        objsMap.put('ProductClassificationAttr', productClassificationAttrs);
        insert productClassificationAttrs;

    }

    static void createProduct2() {
        List<SObject> product2 = EUSalesRLMSampleData.getObjects('Product2');
        // Query the RecordType Id for 'Technical' on the Product2 object
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Product2' AND DeveloperName = 'Technical' WITH USER_MODE LIMIT 1 ];
        RecordType commercialRt = [SELECT Id FROM RecordType WHERE SObjectType = 'Product2' AND DeveloperName = 'Commercial' WITH USER_MODE LIMIT 1];
        for (integer i = 0; i < product2.size(); i++) {
            if (product2[i].get('BasedOnId') != null) {
                string basedOnId = getIdFor((String)product2[i].get('BasedOnId'), objsMap.get('ProductClassification'));
                product2[i].put('BasedOnId', basedOnId);
            }
            if (product2[i].get('UnitOfMeasureId') != null) {
                product2[i].put('UnitOfMeasureId', getIdFor((String)product2[i].get('UnitOfMeasureId'), objsMap.get('UnitOfMeasure')));
            }
            if (product2[i].get('RecordTypeId') == 'Technical') {
                product2[i].put('RecordTypeId', rt.Id);
            } else {
                product2[i].put('RecordTypeId', commercialRt.Id);
            }
        }
        objsMap.put('Product2', product2);
        insert product2;
    }

    static void createProductComponentGroup() {
        List<SObject> productComponentGroup = EUSalesRLMSampleData.getObjects('ProductComponentGroup');
        for (integer i = 0; i < productComponentGroup.size(); i++) {
            if (productComponentGroup[i].get('ParentProductId') != null) {
                string parentProductId = getIdFor((String)productComponentGroup[i].get('ParentProductId'), objsMap.get('Product2'));
                productComponentGroup[i].put('ParentProductId', parentProductId);
            }
        }
        objsMap.put('ProductComponentGroup', productComponentGroup);
        insert productComponentGroup;
    }

    static void createProductRelatedComponent() {
        String productRelationshipTypeId = null;
        try {
            List<ProductRelationshipType> productRelationshipTypeList = [SELECT Id FROM ProductRelationshipType WHERE Name = 'Bundle to Bundle Component Relationship' WITH USER_MODE LIMIT 1];
            if (!productRelationshipTypeList.isEmpty()) {
                productRelationshipTypeId = productRelationshipTypeList[0].Id;
            }
        } catch (Exception e) {
            System.debug('Error: Failed to retrieve ProductRelationshipType' + e.getMessage());
        }
        List<SObject> productRelatedComponents = EUSalesRLMSampleData.getObjects('ProductRelatedComponent');
        for (SObject productRelatedComponent : productRelatedComponents) {
            productRelatedComponent.put('ChildProductId', getIdFor((String)productRelatedComponent.get('ChildProductId'), objsMap.get('Product2')));
            productRelatedComponent.put('ParentProductId', getIdFor((String)productRelatedComponent.get('ParentProductId'), objsMap.get('Product2')));
            productRelatedComponent.put('ProductComponentGroupId', getIdFor((String)productRelatedComponent.get('ProductComponentGroupId'), objsMap.get('ProductComponentGroup'), 'ProductRelatedComponent'));
            productRelatedComponent.put('ProductRelationshipTypeId', productRelationshipTypeId);
        }
        objsMap.put('ProductRelatedComponent', productRelatedComponents);
        insert productRelatedComponents;
    }

    static void createProductSellingModel() {
            // Fetch existing 'One Time' and 'Evergreen - Monthly' ProductSellingModel records
            List<ProductSellingModel> psmList = [SELECT Id, Name FROM ProductSellingModel WHERE Name IN ('One Time', 'Evergreen - Monthly', 'Term Defined - Monthly') WITH USER_MODE];
            // Update the PSMMap with existing records
            for (ProductSellingModel psm : psmList) {
                PSMMap.put(psm.Name, psm.Id);
            }       
            // Retrieve new ProductSellingModels from sample data
            List<SObject> productSellingModels = EUSalesRLMSampleData.getObjects('ProductSellingModel');
            List<SObject> newProductSellingModels = new List<SObject>();
            // Check which ProductSellingModels need to be created
            for (SObject productSellingModel : productSellingModels) {
                String PSMName = (String) productSellingModel.get('Name');         
                // Add only if it does not already exist in PSMMap
                if (!PSMMap.containsKey(PSMName)) {
                    newProductSellingModels.add(productSellingModel);
                }
            }
            // Insert missing ProductSellingModels and update PSMMap
            if (!newProductSellingModels.isEmpty()) {
                insert newProductSellingModels;
                // Add newly inserted records to PSMMap
                for (SObject psm : newProductSellingModels) {
                    PSMMap.put((String) psm.get('Name'), (String) psm.get('Id'));
                }
            }
            // Combine new and existing ProductSellingModels before storing in objsMap
            List<SObject> allProductSellingModels = new List<SObject>();
            allProductSellingModels.addAll(newProductSellingModels);
            allProductSellingModels.addAll(psmList); // Add pre-existing records
            objsMap.put('ProductSellingModel', allProductSellingModels);
            // Process ProductSellingModelOption
            List<SObject> productSellingModelOptions = EUSalesRLMSampleData.getObjects('ProductSellingModelOption');
            for (SObject option : productSellingModelOptions) {
                // Map Product2Id correctly
                if (option.get('Product2Id') != null) {
                    String product2Id = getIdFor((String) option.get('Product2Id'), objsMap.get('Product2'));
                    option.put('Product2Id', product2Id);
                }
                // Map ProductSellingModelId using PSMMap
                if (option.get('ProductSellingModelId') != null) {
                    String sellingModelName = (String) option.get('ProductSellingModelId');
                    if (PSMMap.containsKey(sellingModelName)) {
                        option.put('ProductSellingModelId', PSMMap.get(sellingModelName));
                    }
                }
            }
            // Insert ProductSellingModelOptions
            if (!productSellingModelOptions.isEmpty()) {
                insert productSellingModelOptions;
                objsMap.put('ProductSellingModelOption', productSellingModelOptions);
            }
    }    

    static void createPricebookEntry() {
        List<SObject> pricebookEntry = EUSalesRLMSampleData.getObjects('PricebookEntry');
        String pricebook2Id =null;
        try {
            List<Pricebook2> pricebook2List = [SELECT Id FROM Pricebook2 WHERE Name = 'Standard Price Book' AND IsStandard = true WITH USER_MODE LIMIT 1];
            if (!pricebook2List.isEmpty()) {
                pricebook2Id = pricebook2List[0].Id;
            }
        } catch (Exception e) {
            System.debug('Error: Failed to retrieve PriceBook' + e.getMessage());
        }

        for (integer i = 0; i < pricebookEntry.size(); i++) {
            if (pricebookEntry[i].get('Product2Id') != null) {
                string product2Id = getIdFor((String)pricebookEntry[i].get('Product2Id'), objsMap.get('Product2'));
                pricebookEntry[i].put('Product2Id', product2Id);
            }
            if (pricebookEntry[i].get('ProductSellingModelId') != null) {
                String psmName = (String) pricebookEntry[i].get('ProductSellingModelId');
                
                if (PSMMap.containsKey(psmName)) {
                    pricebookEntry[i].put('ProductSellingModelId', PSMMap.get(psmName));
                }
            }
            if (pricebookEntry[i].get('Pricebook2Id') != null) {
                pricebookEntry[i].put('Pricebook2Id', pricebook2Id);
            }
        }
        objsMap.put('PricebookEntry', pricebookEntry);
        insert pricebookEntry;
    }

    static void createProductCatalog() {
        List<SObject> productCatalog = EUSalesRLMSampleData.getObjects('ProductCatalog');
        objsMap.put('ProductCatalog', productCatalog);
        insert productCatalog;
    }

    static void createProductCategory() {
        List<SObject> productCategory = EUSalesRLMSampleData.getObjects('ProductCategory');
        for (integer i = 0; i < productCategory.size(); i++) {
            if (productCategory[i].get('CatalogId') != null) {
                string catalogId = getIdFor((String)productCategory[i].get('CatalogId'), objsMap.get('ProductCatalog'));
                productCategory[i].put('CatalogId', catalogId);
            }
        }
        objsMap.put('ProductCategory', productCategory);
        insert productCategory;
    }

    static void createProductCategoryProduct() {
        List<SObject> productCategoryProducts = EUSalesRLMSampleData.getObjects('ProductCategoryProduct');
        for (SObject productCategoryProduct : productCategoryProducts) {
            productCategoryProduct.put('ProductCategoryId', getIdFor((String)productCategoryProduct.get('ProductCategoryId'), objsMap.get('ProductCategory')));
            productCategoryProduct.put('ProductId', getIdFor((String)productCategoryProduct.get('ProductId'), objsMap.get('Product2')));
        }
        objsMap.put('ProductCategoryProduct', productCategoryProducts);
        insert productCategoryProducts;
    }

    static void createProductAttributeDefinition() {
        List<SObject> productAttributeDefinitions = EUSalesRLMSampleData.getObjects('ProductAttributeDefinition');
        for (SObject productAttributeDefinition : productAttributeDefinitions) {
            productAttributeDefinition.put('Name', (String)productAttributeDefinition.get('AttributeDefinitionId'));
            productAttributeDefinition.put('Product2Id', getIdFor((String)productAttributeDefinition.get('Product2Id'), objsMap.get('Product2')));
            productAttributeDefinition.put('AttributeCategoryId', getIdFor((String)productAttributeDefinition.get('AttributeCategoryId'), objsMap.get('AttributeCategory')));
            productAttributeDefinition.put('AttributeDefinitionId', getIdFor((String)productAttributeDefinition.get('AttributeDefinitionId'), objsMap.get('AttributeDefinition')));
            productAttributeDefinition.put('ProductClassificationAttributeId', getIdFor((String)productAttributeDefinition.get('ProductClassificationAttributeId'), objsMap.get('ProductClassificationAttr')));
        }
        objsMap.put('ProductAttributeDefinitions', productAttributeDefinitions);
        insert productAttributeDefinitions;
        createAttrPicklistExcludedValue();
    }

    static void createAttrPicklistExcludedValue() {
        List<SObject> productAttributeDefinitions = objsMap.get('ProductAttributeDefinitions');
        List<String> serviceTypes = new List<String>{'Gas', 'Water', 'Electricity'};
        List<AttrPicklistExcludedValue> attrPicklistExcludedValue = new List<AttrPicklistExcludedValue>();
        for (SObject productAttributeDefinition : productAttributeDefinitions) {
            if(productAttributeDefinition.get('Name').equals('Service Type')) {
                for(String type: serviceTypes) {
                    if(!productAttributeDefinition.get('DefaultValue').equals(type)) {
                        attrPicklistExcludedValue.add( new AttrPicklistExcludedValue(
                            AttributeId = productAttributeDefinition.Id,
                            Name = type,
                            AttributePicklistValueId = getIdFor(type, objsMap.get('AttributePicklistValue')))
                        );
                    } 
                }
             }
        }
        insert attrPicklistExcludedValue;
    }

    public static void linkImages() {
        List<ContentDocumentLink> links = new List<ContentDocumentLink>();
        List<SObject> prods = objsMap.get('Product2');
        List<String> allPossibleTitles = getAllPossibleTitles(prods, 'ProductCode');
        List<ContentDocument> cds = [Select Id, Title from ContentDocument where Title IN :allPossibleTitles];
        //Product
        for (SObject prod: prods) {
            for (ContentDocument cd: cds) {
                if (prod.get('ProductCode') == cd.Title) {
                    links.add(new ContentDocumentLink(LinkedEntityId = prod.Id, ContentDocumentId = cd.Id));
                }
            }
        }
        insert links;
        updateProductRecords();
    }

    public static void updateProductRecords () {
        List<Product2> products = new List<Product2>();
        List<ContentDocumentLink> cdls = [Select LinkedEntityId, ContentDocument.LatestPublishedVersionId from ContentDocumentLink where LinkedEntityId in (Select Id from Product2) WITH USER_MODE];
        for (ContentDocumentLink cdl: cdls) {
           Product2 prod = new Product2(Id=cdl.LinkedEntityId, DisplayUrl ='/sfc/servlet.shepherd/version/download/' + cdl.ContentDocument.LatestPublishedVersionId);
           products.add(prod);
        }
  
        update products;
    }

    static List<String> getAllPossibleTitles(List<SObject> objects, String field) {
        List<String> allPossibleTitles = new List<String>();
        for (SObject obj: objects) {
            String val = (String)obj.get(field);
            allPossibleTitles.add(val);
        }
        return allPossibleTitles;
    }

    static String getIdFor(String name, List<Sobject> fromObjects) {
        return getIdFor(name, fromObjects, '');
    }

    static String getIdFor(String name, List<Sobject> fromObjects, String currentObject) {
        if (name == null) return null;
        
        for (SObject obj : fromObjects) {
            if (name.equals(obj.get('Name'))) {
                return (String)obj.get('Id');
            } else if (currentObject.equals('ProductRelatedComponent') && name.equals(obj.get('Code'))) {
                return (String)obj.get('Id');
            }
        }
        return null;
    }
}