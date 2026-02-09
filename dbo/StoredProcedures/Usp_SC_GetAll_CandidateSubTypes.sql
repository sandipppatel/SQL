
CREATE PROCEDURE [Usp_SC_GetAll_CandidateSubTypes]      
-- =============================================      
-- Author  :vishakha thorave   
-- Create date : 09/10/2024      
-- Description : Get All candidate categories     
--Parameters : Exec Usp_SC_GetAll_CandidateSubTypes     
-- =============================================       
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;      
  select CandidateSubTypeMasterID,CandidateSubTypeText from CandidateSubtypeMaster where IsActive = 1   
 END TRY      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling;      
 END CATCH;      
END;

GO

