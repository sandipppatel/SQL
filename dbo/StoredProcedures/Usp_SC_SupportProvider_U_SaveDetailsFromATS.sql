    
                  
 CREATE PROCEDURE[Usp_SC_SupportProvider_U_SaveDetailsFromATS]                                   
-- =============================================                           
-- Author  : Ravisha                    
-- Create date : 02-Oct-2024                           
-- Description :Support provider - Save Organisation details                           
                     
-- =============================================                
@SupportProviderID INT = 0,        
@CompanyTypeID INT = 0,          
@SupportProviderName varchar(100) = null,          
@Address1 varchar(200) = null,          
@CountryID   INT=0,               
@PostalCode  NVARCHAR(10) = NULL,                  
@ZIPCodeID    NVARCHAR(10)   = NULL,          
@Phone  VARCHAR(15) = NULL,           
@CompanyWebsiteText VARCHAR(255) = NULL,          
@RCIUserID INT = 0,          
@IsVerify BIT = 0,          
@IsActive BIT =0,        
@ServiceOfferID INT = 0,        
@IsVMP BIT = 0,          
@RestrictVisibility BIT = 0,          
@Comments VARCHAR(MAX) = NULL,          
@AboutSupportProvider VARCHAR(1000) = NULL,          
@CreatedOrModifiedID INT = 0,           
@OtherEduCategory NVARCHAR(600) = NULL,          
@OtherGovtCategory NVARCHAR(600) = NULL,          
@OtherProviderCategory NVARCHAR(600) = NULL,         
@dtBusinessTypeTxn TT_SC_SUPPLIERREGISTRATIONTXNTABLESTYPE READONLY,                  
@dtEducationCategory TT_SC_SupplierRegistrationTxnTablesType READONLY,              
@dtGovtAgencyCategory TT_SC_SupplierRegistrationTxnTablesType READONLY,              
@dtProvidersCategory TT_SC_SupplierRegistrationTxnTablesType READONLY,              
@dtPopulationSupport TT_SC_SupplierRegistrationTxnTablesType READONLY,              
@dtRegionServed TT_SC_SupplierRegistrationTxnTablesType READONLY,              
@dtSupportLevel TT_SC_SupplierRegistrationTxnTablesType READONLY,              
@dtCertifications TT_SC_SupplierRegistrationTxnTablesType READONLY              
AS                           
BEGIN                           
 BEGIN TRY                           
  SET NOCOUNT ON;                           
  BEGIN TRANSACTION;                           
          
   DECLARE @ID INT, @CityID INT = 0,@AddressID INT = 0, @SupportProviderCode VARCHAR(20) = NULL;            
   DECLARE @OtherGovtAgencyCatID INT = 0, @OtherProviderCatID INT = 0, @OtherEducationCatID INT = 0;    
   IF (@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)      
   BEGIN      
  SELECT @ZIPCodeID = ZIPCodeID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCode = @PostalCode;       
   END      
      
   SELECT @CityID = CityID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCodeID = @ZIPCodeID            
   SET @OtherGovtAgencyCatID = (SELECT TOP 1 KEYVALUE from AppConfig where KeyText = 'Provider.OtherGovtAgencyCatID');    
   SET @OtherProviderCatID = (SELECT TOP 1 KEYVALUE from AppConfig where KeyText = 'Provider.OtherProviderCatID');    
   SET @OtherEducationCatID = (SELECT TOP 1 KEYVALUE from AppConfig where KeyText = 'Provider.OtherEducationCatID');    
       
   IF (@SupportProviderID IS NOT NULL AND @SupportProviderID <> 0 AND        
     EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK) WHERE SupportProviderId = @SupportProviderID ))                                                    
   BEGIN              
    UPDATE [dbo].[SupportProviderMaster]        
       SET [SupportProviderName] = @SupportProviderName        
       ,[IsActive] = @IsActive        
       ,[ServiceOfferID] = @ServiceOfferID        
       ,[Comments] = @Comments        
       ,[AboutSupportProvider] = @AboutSupportProvider        
       ,[RCIUserID] = @RCIUserID        
       ,[ModifiedBy] = @CreatedOrModifiedID        
       ,[ModifiedDate] = GETDATE()        
       ,[IsVMP] = @IsVMP        
       ,[RestrictVisibility] = @RestrictVisibility        
       ,[CompanyTypeID] = @CompanyTypeID        
     WHERE SupportProviderID = @SupportProviderID;        
        
    --update verification details        
    DECLARE @OldIsVerify BIT = NULL;        
     SET @OldIsVerify =          
                            (          
                        SELECT IsVerify          
     FROM SupportProviderMaster WITH (NOLOCK)          
                                WHERE SupportProviderID = @SupportProviderID         
                            );         
    IF @OldIsVerify <> @IsVerify OR @IsVerify = 1          
    BEGIN          
     UPDATE SupportProviderMaster          
     SET       
   IsVerify = @IsVerify,  
      VerifyBy = @CreatedOrModifiedID,          
      VerifyDate = GETDATE()          
     WHERE SupportProviderID = @SupportProviderID;          
    END        
            
    --update the address        
    IF EXISTS(SELECT 1 FROM SupportProviderAddressTxn WITH(NOLOCK) WHERE SupportProviderID = @SupportProviderID)        
    BEGIN        
     SET @AddressID = (SELECT TOP 1 AddressID FROM SupportProviderAddressTxn WITH(NOLOCK)         
                WHERE  SupportProviderID = @SupportProviderID)        
     IF (@AddressID IS NOT NULL AND @AddressID <> 0)        
     BEGIN        
      UPDATE AddressMaster        
         SET Address1 = @Address1,        
          ZIPCodeID = @ZIPCodeID,        
          CountryID = @CountryID,        
          CityID = @CityID        
       WHERE AddressID = @AddressID;        
     END;        
     ELSE        
     BEGIN        
      INSERT INTO AddressMaster          
           (Address1          
           ,ZIPCodeID          
             ,CountryID          
            ,CityID)                
          VALUES (@Address1          
              ,@ZIPCodeID          
              ,@CountryID          
              ,@CityID)         
              
      SET @AddressID = IDENT_CURRENT('AddressMaster');                  
        
      UPDATE SupportProviderAddressTxn         
         SET AddressID = @AddressID         
       WHERE SupportProviderID = @SupportProviderID        
     END;        
        
    END;        
    ELSE        
    BEGIN        
     INSERT INTO AddressMaster          
           (Address1          
           ,ZIPCodeID          
             ,CountryID          
            ,CityID)                
          VALUES (@Address1          
              ,@ZIPCodeID          
              ,@CountryID          
              ,@CityID)         
        
     SET @AddressID = IDENT_CURRENT('AddressMaster');          
     INSERT INTO [dbo].SupportProviderAddressTxn           
          (AddressID          
          ,SupportProviderID          
          ,CreatedBy          
          ,CreatedDate)                           
       VALUES (@AddressID          
          ,@SupportProviderID          
          ,@CreatedOrModifiedID          
          ,GETDATE());          
        
    END;        
        
    -- Business Type Txn            
    DELETE FROM SupportProviderBusinessTypeTxn WHERE SupportProviderID = @SupportProviderID;                                 
    INSERT INTO [dbo].[SupportProviderBusinessTypeTxn] (BusinessTypeID, SupportProviderID, CreatedBy, CreatedDate)            
    SELECT TxnTableID, @SupportProviderID, @CreatedOrModifiedID, GETDATE()             
    FROM @dtBusinessTypeTxn;           
        
     -- Education Categories Txns            
    DELETE FROM SupportProviderEducationCategoryTxn WHERE SupportProviderID = @SupportProviderID;            
    INSERT INTO [dbo].SupportProviderEducationCategoryTxn (EducationCategoryID, [SupportProviderID], Comment, CreatedBy, CreatedDate)             
    SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 EducationCategoryID FROM EducationCategoryMaster WITH(NOLOCK)          
    where EducationCategoryID = @OtherEducationCatID) THEN @OtherEduCategory ELSE NULL END, @CreatedOrModifiedID, GetDate()            
    FROM @dtEducationCategory;            
                    
    -- Govt Agency Categories Txns             
    DELETE FROM SupportProviderGovtAgencyCategoryTxn WHERE SupportProviderID = @SupportProviderID;            
    INSERT INTO [dbo].[SupportProviderGovtAgencyCategoryTxn] ([GovtAgencyCategoryID], [SupportProviderID], Comment, CreatedBy, CreatedDate)             
    SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 ProviderCategoryID FROM ProviderCategoryMaster          
    WITH(NOLOCK) where ProviderCategoryID = @OtherGovtAgencyCatID) THEN @OtherGovtCategory ELSE NULL END, @CreatedOrModifiedID, GetDate()            
    FROM @dtGovtAgencyCategory;               
                     
    -- Provider Categories Txns             
    DELETE FROM SupportProviderCategoryTxn WHERE SupportProviderID = @SupportProviderID;            
    INSERT INTO [dbo].[SupportProviderCategoryTxn] ([ProviderCategoryID], [SupportProviderID], Comment,  CreatedBy, CreatedDate)             
    SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 ProviderCategoryID FROM ProviderCategoryMaster          
    WITH(NOLOCK) where ProviderCategoryID = @OtherProviderCatID) THEN @OtherProviderCategory ELSE NULL END, @CreatedOrModifiedID, GetDate()            
    FROM @dtProvidersCategory;              
                  
                
    -- Populations Supported Txns            
    DELETE FROM SupportProviderPopulationSupportTxn WHERE SupportProviderID =@SupportProviderID;            
    INSERT INTO [dbo].[SupportProviderPopulationSupportTxn] ([PopulationSupportID], [SupportProviderID],CreatedBy,CreatedDate)            
    SELECT TxnTableID,@SupportProviderID,@CreatedOrModifiedID,GetDate()          
    FROM @dtPopulationSupport;            
            
    -- Region Served Txns            
    DELETE FROM SupportProviderRegionServedTxn WHERE SupportProviderID = @SupportProviderID;                
    INSERT INTO [dbo].[SupportProviderRegionServedTxn] (RegionServedID, SupportProviderID, CreatedBy, CreatedDate)            
    SELECT TxnTableID, @SupportProviderID, @CreatedOrModifiedID, GETDATE()            
    FROM @dtRegionServed;            
            
    -- Levels Txns            
    DELETE FROM SupportProviderSupportLevelTxn WHERE SupportProviderID = @SupportProviderID;                
    INSERT INTO [dbo].[SupportProviderSupportLevelTxn] (SupportLevelID, SupportProviderID, CreatedBy, CreatedDate)            
    SELECT TxnTableID, @SupportProviderID, @CreatedOrModifiedID, GETDATE()            
    FROM @dtSupportLevel;            
            
    -- Certifications Txns            
    DELETE FROM SupportProviderCertificationTxn WHERE SupportProviderID = @SupportProviderID;            
    INSERT INTO [dbo].[SupportProviderCertificationTxn] ([CertificationsID], [SupportProviderID], CreatedBy, CreatedDate)            
    SELECT TxnTableID,@SupportProviderID, @CreatedOrModifiedID, GETDATE()            
    FROM @dtCertifications;         

	UPDATE SupportProviderWebsite  SET WebSiteText = @CompanyWebsiteText         
    WHERE SupportProviderID = @SupportProviderID     
        
    SELECT @SupportProviderID;             
        
   END;               
                             
  COMMIT TRANSACTION;                           
                              
 END TRY                           
 BEGIN CATCH                           
  IF @@TRANCOUNT > 0                           
  BEGIN                           
  ROLLBACK TRANSACTION;                           
  END;                           
  EXEC dbo.Usperrorhandling;                           
 END CATCH;                           
END;

GO

