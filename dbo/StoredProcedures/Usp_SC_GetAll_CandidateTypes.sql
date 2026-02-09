
  
CREATE PROCEDURE [Usp_SC_GetAll_CandidateTypes]    
-- =============================================    
-- Author  : vishakha Thorave   
-- Create date : 07/10/2024    
-- Description : Get All candidate categories   
--Parameters : Exec Usp_SC_GetAll_CandidateTypes  
-- =============================================     
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  select CandidateTypeId,CandidateTypeText from CandidatetypeMaster where IsActive = 1 
 END TRY    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling;    
 END CATCH;    
END;

GO

