
CREATE PROCEDURE [Usp_SC_GetAll_LoginMasterTypes]      
-- =============================================      
-- Author  :vishakha thorave   
-- Create date : 16/10/2024      
-- Description : Get All login types 
--Parameters : Exec Usp_SC_GetAll_LoginMasterTypes    
-- =============================================       
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;  
  select LoginTypeID, LoginTypeText from LoginTypeMaster where IsActive = 1 
 END TRY      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling;      
 END CATCH;      
END;

GO

