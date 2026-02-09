
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_OrganizationFocus]    
-- =============================================    
-- Author  : Shilpa Kulkarni     
-- Create date : 14 Apr 2024    
-- Description : Insert or update SupportProviderMaster's txn tables      
-- =============================================    
    @CompanyName VARCHAR(200) = 0,     
    @dtPopulationSupport TT_SC_SupplierRegistrationTxnTablesType READONLY, -- Population    
    @dtEducationCategory TT_SC_SupplierRegistrationTxnTablesType READONLY, -- Education    
    @dtGovtAgencyCategory TT_SC_SupplierRegistrationTxnTablesType READONLY, -- Government    
    @dtProvidersCategory TT_SC_SupplierRegistrationTxnTablesType READONLY, -- Partner/Provider    
    @dtCertifications TT_SC_SupplierRegistrationTxnTablesType READONLY, -- Certifications    
    @OtherEduCategory VARCHAR(200) = NULL,    
    @OtherGovtCategory VARCHAR(200) = NULL,    
    @OtherProviderCategory VARCHAR(200) = NULL,    
    @UserID INT = 0  
AS    
BEGIN    
    BEGIN TRY    
        SET NOCOUNT ON;    
    
        DECLARE @SupportProviderID INT = 0                
       
        SELECT @SupportProviderID = SupportProviderID FROM SupportProviderMaster WHERE SupportProviderName = @CompanyName    
  
        IF (@SupportProviderID <> 0 AND @SupportProviderID IS NOT NULL)    
        BEGIN                                                               
            DELETE FROM SupportProviderPopulationSupportTxn WHERE SupportProviderID =@SupportProviderID;    
            INSERT INTO [dbo].[SupportProviderPopulationSupportTxn] ([PopulationSupportID], [SupportProviderID],CreatedBy,CreatedDate)    
            SELECT TxnTableID,@SupportProviderID,@UserID,GetDate()  
            FROM @dtPopulationSupport;    
    
            DELETE FROM SupportProviderEducationCategoryTxn WHERE SupportProviderID = @SupportProviderID;    
            INSERT INTO [dbo].SupportProviderEducationCategoryTxn (EducationCategoryID, [SupportProviderID], Comment, CreatedBy, CreatedDate)     
            SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 EducationCategoryID FROM EducationCategoryMaster WITH(NOLOCK)  
   where EducationCategoryText='Other') THEN @OtherEduCategory ELSE NULL END, @UserID, GetDate()    
            FROM @dtEducationCategory;     
    
            DELETE FROM SupportProviderGovtAgencyCategoryTxn WHERE SupportProviderID = @SupportProviderID;    
            INSERT INTO [dbo].[SupportProviderGovtAgencyCategoryTxn] ([GovtAgencyCategoryID], [SupportProviderID], Comment, CreatedBy, CreatedDate)     
            SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 GovtAgencyCategoryID FROM GovtAgencyCategoryMaster  
   WITH(NOLOCK) where GovtAgencyCategoryText='Other') THEN @OtherGovtCategory ELSE NULL END, @UserID, GetDate()    
            FROM @dtGovtAgencyCategory;     
    
            DELETE FROM SupportProviderCategoryTxn WHERE SupportProviderID = @SupportProviderID;    
            INSERT INTO [dbo].[SupportProviderCategoryTxn] ([ProviderCategoryID], [SupportProviderID], Comment, CreatedBy, CreatedDate)     
            SELECT TxnTableID,@SupportProviderID, CASE WHEN TxnTableID = (SELECT TOP 1 ProviderCategoryID FROM ProviderCategoryMaster   
   WITH(NOLOCK) where ProviderCategoryText='Other') THEN @OtherProviderCategory ELSE NULL END, @UserID, GetDate()    
            FROM @dtProvidersCategory;     
    
            DELETE FROM SupportProviderCertificationTxn WHERE SupportProviderID = @SupportProviderID;    
            INSERT INTO [dbo].[SupportProviderCertificationTxn] ([CertificationsID], [SupportProviderID], CreatedBy, CreatedDate)    
            SELECT TxnTableID,@SupportProviderID, @UserID, GETDATE()    
            FROM @dtCertifications;     
        END;    
      
        SELECT @SupportProviderID;    
    END TRY    
    BEGIN CATCH    
        EXEC dbo.Usperrorhandling;    
    END CATCH;    
END;

GO

