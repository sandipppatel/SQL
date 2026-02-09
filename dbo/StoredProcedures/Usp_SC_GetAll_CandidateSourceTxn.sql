
CREATE PROCEDURE [Usp_SC_GetAll_CandidateSourceTxn]      
-- =============================================      
-- Author  :vishakha thorave   
-- Create date : 16/10/2024      
-- Description : Get All login types 
--Parameters : Exec Usp_SC_GetAll_CandidateSourceTxn  
-- ============================================= 
@CandidateSourceMasterID INT = 0
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON;  
		select 
			CandidateSourceTxnID, 
			SourceText 
		from CandidateSourceTxn 
		where IsActive = 1 
		and CandidateSourceMasterID = @CandidateSourceMasterID
 END TRY      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling;      
 END CATCH;      
END;

GO

