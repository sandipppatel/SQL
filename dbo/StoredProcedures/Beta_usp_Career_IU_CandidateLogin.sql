

CREATE PROCEDURE [Beta_usp_Career_IU_CandidateLogin]
	/*
Author		: Shailesh Desai
Created On	: 10/May/2023
Description	: [Beta_usp_Career_IU_CandidateLogin]
Parameters	:EXEC  [dbo].[Beta_usp_Career_IU_CandidateLogin]
			
*/
@CandidateID INT = 1		

AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		--DECLARE @ID INT

			IF EXISTS(SELECT 1 FROM CandidateLoginTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID AND DATEDIFF(d, LoginTimeStamp, GETDATE()) = 0)
				BEGIN
					UPDATE CandidateLoginTxn SET LogoutTimeStamp=GETDATE() 
						WHERE CandidateID=@CandidateID AND DATEDIFF(d, LoginTimeStamp, GETDATE()) = 0 AND LogoutTimeStamp IS NULL
				END
			  				
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

