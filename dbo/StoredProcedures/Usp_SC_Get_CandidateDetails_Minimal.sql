
    
CREATE PROCEDURE [dbo].[Usp_SC_Get_CandidateDetails_Minimal]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 11-07-2023    
-- Description: Get candidate minimal details    
-- EXEC Usp_SC_Get_CandidateDetails_Minimal 3    
/*  
19.01 Suchit  Mobile Added  
*/  
-- =============================================    
@CandidateID AS INT = 0    
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
   SELECT     
 CM.FirstName,    
 CM.LastName,    
 CM.CandidateID,    
 CM.CompanyID,    
 CM.Email,CM.Mobile   
FROM     
CandidateMaster CM WITH(NOLOCK)    
WHERE CM.CandidateID = @CandidateID    
 END TRY    
 BEGIN CATCH     
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

