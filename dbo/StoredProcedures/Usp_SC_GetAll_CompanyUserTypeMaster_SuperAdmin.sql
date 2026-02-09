
CREATE PROCEDURE [Usp_SC_GetAll_CompanyUserTypeMaster_SuperAdmin]  
-- =============================================  
-- Author:  Aravindhan
-- Create date: 25-OCT - 2024  
-- Description: Get all Company user type  
-- =============================================  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
    -- Insert statements for procedure here  
 BEGIN TRY  
    
  SELECT   
   CompanyUserTypeID,  
   CompanyUserType AS CompanyUserTypeText  
  FROM CompanyUserTypeMaster WITH(NOLOCK)   
  WHERE CompanyUserTypeID <> 5
    
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
 END CATCH  
  
 SET NOCOUNT OFF;  
END

GO

