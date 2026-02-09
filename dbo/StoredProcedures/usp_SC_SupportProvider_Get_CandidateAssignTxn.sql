
CREATE PROCEDURE[usp_SC_SupportProvider_Get_CandidateAssignTxn] 
-- ============================================= 
-- Author		:Shilpa Kulkarni 
-- Create date	: 12-Aug-2024 
-- Description	: Insert or Update Candidate assign for support provider users 
-- ============================================= 
@SupportProviderID int = 0, 
@CandidateID int = 0 
AS 
BEGIN 
	BEGIN TRY 
	SET NOCOUNT ON; 
		BEGIN 
			SELECT UserID 
			FROM SupportProviderCandidateAssignTxn WITH (NOLOCK) 
			WHERE CandidateID = @CandidateID AND SupportProviderID = @SupportProviderID and IsCandidateAssignActive=1; 
			
	END	      
END TRY        
		BEGIN CATCH 
			EXEC dbo.uspErrorHandling  
END CATCH; 
END

GO

