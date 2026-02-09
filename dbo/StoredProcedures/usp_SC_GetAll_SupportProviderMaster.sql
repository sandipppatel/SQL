
  
  
  
CREATE PROCEDURE[usp_SC_GetAll_SupportProviderMaster]  
-- =============================================  
-- Author  : Jaimin Patel  
-- Create date : 09-12-2024  
-- Description : Get All Support Provider Master List  
-- =============================================  
 --@CompanyID tinyint=1   
  
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
  
  Select SupportProviderID,SupportProviderName   
  from SupportProviderMaster where IsActive = 1
     
 END TRY         
  BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

