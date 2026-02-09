
CREATE PROCEDURE[Usp_SC_SupportProvider_U_OrganizationDetails]  
    @UserID INT = 0,  
    @StreetAddress VARCHAR(250),  
    @CountryID INT = 0,  
    @ZIPCode VARCHAR(10) = NULL,  
    @Phone VARCHAR(15) = NULL,  
    @Website VARCHAR(100) = NULL,  
    @OtherEduCategory VARCHAR(50) = NULL,  
    @OtherGovtCategory VARCHAR(50) = NULL,  
    @dtBusinessType TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtEducationCategory TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtGovtAgencyCategory TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtProvidersCategory TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtPopulationSupport TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtRegionServed TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtSupportLevel TT_SC_SupplierRegistrationTxnTablesType READONLY,  
    @dtCertifications TT_SC_SupplierRegistrationTxnTablesType READONLY  
AS  
BEGIN  
    SET NOCOUNT ON;   
   
    DECLARE @SupportProviderID INT = 0,   @ZIPCodeID INT = 0,   @CityID INT = 0,   @AddressId INT =0

    SELECT @SupportProviderID = SupportProviderID FROM SupportProviderUserTxn WITH (NOLOCK) WHERE UserID = @UserID;  
    SELECT @ZIPCodeID = ZIPCodeID FROM ZipCodeMaster WITH (NOLOCK) WHERE ZIPCode = @ZIPCode;  
    SELECT @CityID = CityID FROM ZipCodeMaster WITH (NOLOCK) WHERE ZIPCodeID = @ZIPCodeID;  
      
    BEGIN TRY   
        IF (@SupportProviderID <> 0 AND @SupportProviderID IS NOT NULL)  
        BEGIN  
		    SET @AddressID = (Select AddressID from SupportProviderAddressTxn WHERE SupportProviderID = @SupportProviderID)    
            IF NOT EXISTS (SELECT 1 FROM AddressMaster WITH (NOLOCK) WHERE AddressID = @AddressId)       
            BEGIN  
                INSERT INTO AddressMaster (Address1, ZIPCodeID,  CountryID, CityID)  
                VALUES (@StreetAddress, @ZIPCodeID, @CountryID, @CityID);  
            END       
            ELSE  
            BEGIN  
                UPDATE AddressMaster  
                SET Address1 = @StreetAddress,  
                    ZIPCodeID = @ZIPCodeID,  
                    CountryID = @CountryID,  
                    CityID = @CityID  
                WHERE AddressID = @AddressId;  
            END  
  
            IF EXISTS (SELECT 1 FROM SupportProviderContactTxn WITH (NOLOCK) WHERE SupportProviderID = @SupportProviderID)  
            BEGIN  
                UPDATE SupportProviderContactTxn  
                SET OfficeNumber = @Phone,  
                    ModifiedDate = GETDATE()  
                WHERE SupportProviderID = @SupportProviderID;  
            END  
  
            IF NOT EXISTS (SELECT 1 FROM SupportProviderWebsite WITH (NOLOCK) WHERE SupportProviderID = @SupportProviderID)  
            BEGIN  
                INSERT INTO SupportProviderWebsite (WebsiteText)  
                VALUES (@Website);  
            END  
            ELSE  
            BEGIN  
                UPDATE SupportProviderWebsite  
                SET WebsiteText = @Website  
                WHERE SupportProviderID = @SupportProviderID;  
            END   
     
            -- Business Type Txn  
            DELETE FROM SupportProviderBusinessTypeTxn WHERE SupportProviderID = @SupportProviderID;                       
            INSERT INTO [dbo].[SupportProviderBusinessTypeTxn] (BusinessTypeID, SupportProviderID, CreatedBy, CreatedDate)  
            SELECT TxnTableID, @SupportProviderID, @UserID, GETDATE()   
            FROM @dtBusinessType;  
  
            -- Education Categories Txns  
            DELETE FROM SupportProviderEducationCategoryTxn WHERE SupportProviderID = @SupportProviderID;  
            INSERT INTO [dbo].SupportProviderEducationCategoryTxn (EducationCategoryID, [SupportProviderID], Comment, CreatedBy, CreatedDate)   
            SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 EducationCategoryID FROM EducationCategoryMaster WITH(NOLOCK)
			where EducationCategoryText='Other') THEN @OtherEduCategory ELSE NULL END, @UserID, GetDate()  
            FROM @dtEducationCategory;  
          
            -- Govt Agency Categories Txns   
            DELETE FROM SupportProviderGovtAgencyCategoryTxn WHERE SupportProviderID = @SupportProviderID;  
            INSERT INTO [dbo].[SupportProviderGovtAgencyCategoryTxn] ([GovtAgencyCategoryID], [SupportProviderID], Comment, CreatedBy, CreatedDate)   
            SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 GovtAgencyCategoryID FROM GovtAgencyCategoryMaster
			WITH(NOLOCK) where GovtAgencyCategoryText='Other') THEN @OtherGovtCategory ELSE NULL END, @UserID, GetDate()  
            FROM @dtGovtAgencyCategory;     
            --select * from SupportProviderCategoryTxn
            -- Provider Categories Txns   
            DELETE FROM SupportProviderCategoryTxn WHERE SupportProviderID = @SupportProviderID;  
            INSERT INTO [dbo].[SupportProviderCategoryTxn] ([ProviderCategoryID], [SupportProviderID],  CreatedBy, CreatedDate)   
            SELECT TxnTableID,@SupportProviderID, @UserID, GetDate()  
            FROM @dtProvidersCategory;    
						  
      
            -- Populations Supported Txns  
			DELETE FROM SupportProviderPopulationSupportTxn WHERE SupportProviderID =@SupportProviderID;  
            INSERT INTO [dbo].[SupportProviderPopulationSupportTxn] ([PopulationSupportID], [SupportProviderID],CreatedBy,CreatedDate)  
            SELECT TxnTableID,@SupportProviderID,@UserID,GetDate()
            FROM @dtPopulationSupport;  
  
            -- Region Served Txns  
            DELETE FROM SupportProviderRegionServedTxn WHERE SupportProviderID = @SupportProviderID;      
            INSERT INTO [dbo].[SupportProviderRegionServedTxn] (RegionServedID, SupportProviderID, CreatedBy, CreatedDate)  
            SELECT TxnTableID, @SupportProviderID, @UserID, GETDATE()  
            FROM @dtRegionServed;  
  
            -- Levels Txns  
            DELETE FROM SupportProviderSupportLevelTxn WHERE SupportProviderID = @SupportProviderID;      
            INSERT INTO [dbo].[SupportProviderSupportLevelTxn] (SupportLevelID, SupportProviderID, CreatedBy, CreatedDate)  
            SELECT TxnTableID, @SupportProviderID, @UserID, GETDATE()  
            FROM @dtSupportLevel;  
  
            -- Certifications Txns  
            DELETE FROM SupportProviderCertificationTxn WHERE SupportProviderID = @SupportProviderID;  
            INSERT INTO [dbo].[SupportProviderCertificationTxn] ([CertificationsID], [SupportProviderID], CreatedBy, CreatedDate)  
            SELECT TxnTableID,@SupportProviderID, @UserID, GETDATE()  
            FROM @dtCertifications;
        END  
  
        SELECT @SupportProviderID;   
    END TRY  
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;  
    END CATCH;  
    SET NOCOUNT OFF;  
END

GO

