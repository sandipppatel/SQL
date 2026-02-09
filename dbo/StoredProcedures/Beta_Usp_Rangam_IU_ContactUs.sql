CREATE PROCEDURE [Beta_Usp_Rangam_IU_ContactUs]  
-- =============================================  
-- Author:  Vaibhavi Raval  
-- Create date: 26/03/2019  
-- Description: To insert contact-us page from rangam web site  
-- =============================================  
-- Add the parameters for the stored procedure here  
@Name                VARCHAR(100)  = NULL,  
@PhoneNo             VARCHAR(15)   = NULL,  
@Email               VARCHAR(255)  = NULL,  
@CountryID           INT           = 0,  
@Message             VARCHAR(2000) = NULL,  
@ContactUsCategoryID INT           = 0,  
@CompanyID           INT           = 0  
AS  
     BEGIN  
         -- SET NOCOUNT ON added to prevent extra result sets from  
         -- interfering with SELECT statements.  
         SET NOCOUNT ON;  
  
         -- Insert statements for procedure here  
         BEGIN TRY  
             BEGIN TRANSACTION;  
             INSERT INTO ContactUs(Name,Phone,Email,CountryID,Message,CreatedDate,ContactUsCategoryID,CompanyID)  
             VALUES  
             (@Name,  
              @PhoneNo,  
              @Email,  
              @CountryID,  
              @Message,  
              GETDATE(),  
              @ContactUsCategoryID,  
              @CompanyID  
             );  
             COMMIT TRANSACTION;  
             SELECT CAST(IDENT_CURRENT('ContactUs') AS INT);  
         END TRY  
         BEGIN CATCH  
             IF @@TRANCOUNT > 0  
                 ROLLBACK TRANSACTION;  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

