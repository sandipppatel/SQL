CREATE PROCEDURE [Beta_usp_IU_UpdatePasswordUtility]
-- =============================================
-- Author:		Shailesh Desai
-- Description:	To Update Candidate Password

-- Add the parameters for the stored procedure here

@CandidateRecords Beta_UpdateCandidatePassword READONLY
AS
BEGIN
	BEGIN TRY
				
		SET NOCOUNT ON

		DECLARE @ID INT=0
		BEGIN
				
			--UPDATE [dbo].[CandidateMaster] 
			--					SET PasswordHashEncoded =  tvp.PasswordHashEncoded 
			--					, Salt = tvp.Salt												
			--				 FROM @CandidateRecords tvp 						
			--				Where [dbo].[CandidateMaster].CandidateID = tvp.CandidateID

							--UPDATE [dbo].[UserMaster] 
							--	SET PasswordHashEncoded =  tvp.PasswordHashEncoded 
							--	, Salt = tvp.Salt												
							-- FROM @CandidateRecords tvp 						
							--Where [dbo].[UserMaster].UserID = tvp.CandidateID

							--[HiredCandidateCHKList]
							UPDATE [dbo].[HiredCandidateCHKList] 
								SET PasswordHashEncoded =  tvp.PasswordHashEncoded 
								, Salt = tvp.Salt												
							 FROM @CandidateRecords tvp 						
							Where [dbo].[HiredCandidateCHKList].HiredCandidateCHKLID = tvp.CandidateID


							----ClientHiringManagerMaster
							--UPDATE [dbo].[ClientHiringManagerMaster] 
							--	SET PasswordHashEncoded =  tvp.PasswordHashEncoded 
							--	, Salt = tvp.Salt												
							-- FROM @CandidateRecords tvp 						
							--Where [dbo].[ClientHiringManagerMaster].ClientHiringManagerID = tvp.CandidateID
	END
	SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

