
               
 CREATE PROCEDURE[Usp_SC_SupportProvider_I_SaveDetailsFromATS]                     
-- =============================================                     
-- Author  : Ravisha              
-- Create date : 02-Oct-2024                     
-- Description :Support provider - Save Organisation details                     
               
-- =============================================          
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
    
   DECLARE @ID INT, @UserIDRtn INT= 0,@SupportProviderID INT = 0,@CityID INT = 0,@AddressID INT = 0, @SupportProviderCode VARCHAR(20) = NULL;      
   
   IF (@ZIPCodeID = 0 OR @ZIPCodeID IS NULL)
   BEGIN
		SELECT @ZIPCodeID = ZIPCodeID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCode = @PostalCode;
   END
                        
   SELECT @CityID = CityID from ZipCodeMaster WITH(NOLOCK) WHERE ZIPCodeID = @ZIPCodeID                    
                       
   IF @CountryID = 0                     
   BEGIN                     
    SET @CountryID = 1;                     
   END;                     
                       
   IF(@SupportProviderName IS NOT NULL AND @SupportProviderName <> '')                                     
            BEGIN                     
    --if Name exists already in DB, dont make new entry :                     
    IF(@SupportProviderID = 0  OR NOT EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK) WHERE SupportProviderId = @SupportProviderID ))                                                            
    AND EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK)  WHERE SupportProviderName = @SupportProviderName)                                                 
    BEGIN                     
     SET @ID = (SELECT TOP 1 SupportProviderID FROM SupportProviderMaster WITH (NOLOCK)                 
           WHERE UPPER(SupportProviderName) = UPPER(@SupportProviderName));                                                  
     SET @SupportProviderID = @ID;                     
    END;                     
    ELSE         
    BEGIN    
     -- if company name not exists, make a new entry                     
     IF(@SupportProviderID = 0   OR NOT EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK)                 
               WHERE SupportProviderID = @SupportProviderID ))     
      AND NOT EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK)  WHERE SupportProviderName = @SupportProviderName )                                                                     
     BEGIN                     
      WHILE 1 = 1      
      BEGIN      
       SET @SupportProviderCode =  'TA' + LEFT( NEWID(), 6 );      
       IF NOT EXISTS(SELECT 1 FROM SupportProviderMaster WITH (NOLOCK) WHERE SupportProviderCode = RTRIM(LTRIM(@SupportProviderCode)))      
       BREAK;         
      END;     
    
      INSERT INTO [dbo].SupportProviderMaster                     
         (SupportProviderCode    
         ,SupportProviderName    
         ,IsActive    
   ,ServiceOfferID  
         ,IsVerify    
   ,VerifyBy  
   ,VerifyDate  
         ,Comments    
         ,AboutSupportProvider    
         ,RCIUserID    
         ,CreatedBy    
         ,CreatedDate    
         ,RegistrationSource    
         ,IsVMP    
         ,RestrictVisibility    
         ,CompanyTypeID )                     
       VALUES (@SupportProviderCode    
         ,RTRIM(LTRIM(@SupportProviderName))    
         ,@IsActive   
   ,@ServiceOfferID  
         ,@IsVerify   
   ,CASE    
     WHEN @IsVerify IS NULL    
     THEN NULL    
     ELSE @CreatedOrModifiedID    
    END    
   ,CASE    
     WHEN @IsVerify IS NULL    
     THEN NULL    
    ELSE GETDATE()    
    END  
   ,@Comments    
         ,@AboutSupportProvider    
         ,@RCIUserID    
         ,@CreatedOrModifiedID    
         ,GETDATE()    
         ,'TA-ATS'    
         ,@IsVMP    
         ,@RestrictVisibility    
         ,@CompanyTypeID );    
            
      SET @ID = IDENT_CURRENT('SupportProviderMaster');                     
      SET @SupportProviderID = @ID;                    
      IF (@SupportProviderID <> 0 AND @SupportProviderID IS NOT NULL)                     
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
       --SET @AddressID = (Select AddressID from AddressMaster WHERE Address1 = @OrganizationAddress)                
       --IF NOT EXISTS(SELECT 1 FROM SupportProviderAddressTxn WITH(NOLOCK) WHERE SupportProviderID = @SupportProviderID)                          
       --BEGIN                     
                        
       --END                
       --ELSE                     
       --BEGIN          
       -- SET @AddressID = (Select AddressID from SupportProviderAddressTxn WHERE SupportProviderID = @SupportProviderID)                
            
       -- UPDATE AddressMaster     
       -- SET Address1 = @Address1    
       --  ,ZIPCodeID = @ZIPCodeID                     
       --  ,CountryID = @CountryID     
       --  ,CityID = @CityID     
       -- WHERE AddressID = @AddressID                    
       -- SET @AddressID = IDENT_CURRENT('AddressMaster');                  
       --END                     
       INSERT INTO [dbo].SupportProviderAddressTxn     
          (AddressID    
          ,SupportProviderID    
          ,CreatedBy    
          ,CreatedDate)                     
        VALUES (@AddressID    
          ,@SupportProviderID    
          ,@CreatedOrModifiedID    
          ,GETDATE());                
                    
       IF NOT EXISTS (SELECT 1 FROM SupportProviderBusinessTypeTxn WITH (NOLOCK) WHERE SupportProviderID = @SupportProviderID)                     
       BEGIN                     
        INSERT INTO [dbo].[SupportProviderBusinessTypeTxn]                     
           ([BusinessTypeID]    
           ,[SupportProviderID]    
           ,CreatedDate)                                                                        
          SELECT TxnTableID    
           ,@SupportProviderID    
           ,GETDATE()     
            FROM @dtBusinessTypeTxn;                                                         
       END     
    
       INSERT INTO [dbo].SupportProviderEducationCategoryTxn     
          (EducationCategoryID    
          ,[SupportProviderID]    
          ,Comment    
          ,CreatedBy    
          ,CreatedDate)         
         SELECT TxnTableID    
          ,@SupportProviderID    
          ,CASE WHEN TxnTableID = (SELECT TOP 1 EducationCategoryID FROM EducationCategoryMaster WITH(NOLOCK)      
                WHERE EducationCategoryText='Other')     
           THEN @OtherEduCategory ELSE NULL END    
          ,@CreatedOrModifiedID    
          ,GetDate()        
           FROM @dtEducationCategory;      
    
       INSERT INTO [dbo].[SupportProviderGovtAgencyCategoryTxn]     
          ([GovtAgencyCategoryID], [SupportProviderID], Comment, CreatedBy, CreatedDate)    
         SELECT TxnTableID,    
          @SupportProviderID,    
          CASE     
           WHEN TxnTableID = (SELECT TOP 1 GovtAgencyCategoryID     
                  FROM GovtAgencyCategoryMaster WITH (NOLOCK)     
                  WHERE GovtAgencyCategoryText = 'Other')     
           THEN @OtherGovtCategory     
           ELSE NULL     
          END,     
          @CreatedOrModifiedID,     
          GETDATE()    
           FROM @dtGovtAgencyCategory;    
    
       INSERT INTO [dbo].[SupportProviderCategoryTxn]     
          ([ProviderCategoryID], [SupportProviderID], Comment, CreatedBy, CreatedDate)    
         SELECT TxnTableID,    
          @SupportProviderID,   
     CASE WHEN TxnTableID = (SELECT TOP 1 ProviderCategoryID FROM ProviderCategoryMaster WITH(NOLOCK)      
                WHERE ProviderCategoryText='Other')     
           THEN @OtherProviderCategory ELSE NULL END ,   
          @CreatedOrModifiedID,    
          GETDATE()    
           FROM @dtProvidersCategory;    
    
       INSERT INTO [dbo].[SupportProviderPopulationSupportTxn]     
          ([PopulationSupportID], [SupportProviderID], CreatedBy, CreatedDate)    
         SELECT TxnTableID,    
          @SupportProviderID,    
          @CreatedOrModifiedID,    
          GETDATE()    
           FROM @dtPopulationSupport;    
    
       INSERT INTO [dbo].[SupportProviderRegionServedTxn]     
          (RegionServedID, SupportProviderID, CreatedBy, CreatedDate)    
         SELECT TxnTableID,    
          @SupportProviderID,    
          @CreatedOrModifiedID,    
          GETDATE()    
         FROM     
          @dtRegionServed;    
    
         -- Levels Txns    
       INSERT INTO [dbo].[SupportProviderSupportLevelTxn]     
          (SupportLevelID, SupportProviderID, CreatedBy, CreatedDate)    
         SELECT TxnTableID,    
          @SupportProviderID,    
          @CreatedOrModifiedID,    
          GETDATE()    
         FROM     
          @dtSupportLevel;    
    
         -- Certifications Txns    
       INSERT INTO [dbo].[SupportProviderCertificationTxn]     
          ([CertificationsID], [SupportProviderID], CreatedBy, CreatedDate)    
         SELECT TxnTableID,    
          @SupportProviderID,    
          @CreatedOrModifiedID,    
          GETDATE()    
         FROM     
          @dtCertifications;    
     
       --saving website details    
       IF(@CompanyWebsiteText <> ''  AND @CompanyWebsiteText IS NOT NULL)                                                    
       BEGIN     
        IF NOT EXISTS (SELECT 1 FROM SupportProviderWebsite WITH (NOLOCK) WHERE SupportProviderID = @SupportProviderID)                                                         
        BEGIN                     
         INSERT INTO [dbo].SupportProviderWebsite     
            (WebsiteText    
            ,SupportProviderID)                                                                                                                            
           VALUES (RTRIM(LTRIM(@CompanyWebsiteText))    
            ,@SupportProviderID );                                                                                                             
        END;    
       END;    
       SELECT @SupportProviderID;    
      END;             
     END;     
         
     --IF(@CreatedOrModifiedID > 0)             
     --BEGIN             
     -- Insert Into UserApprovalTxn    
     --    (UserID    
     --    ,StatusID    
     --    ,ApprovedBy    
     --    ,ApprovedDate)              
     --   Values (@UserIDRtn,2,@UserIDRtn,GetDate())             
     --END         
    END    
   END                   
  COMMIT TRANSACTION;                     
  SELECT @UserIDRtn;                     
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

