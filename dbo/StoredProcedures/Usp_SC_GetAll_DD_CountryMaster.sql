  
CREATE PROCEDURE [Usp_SC_GetAll_DD_CountryMaster]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 21-08-2023  
-- Description: Get certificate for dropdown  
-- EXEC Usp_SC_GetAll_DD_CountryMaster 0  
-- =============================================  
@ContinentID AS INT = NULL  
AS     
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY    
  SELECT   
   CAST(CountryID AS NVARCHAR(MAX)) AS value  
   ,CountryName AS text  
    FROM CountryMaster cm WITH(NOLOCK)  
   WHERE cm.IsActive = 1 AND (cm.ContinentID = @ContinentID OR (@ContinentID IS NULL OR @ContinentID = 0))
   ORDER BY CountryID;     
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

