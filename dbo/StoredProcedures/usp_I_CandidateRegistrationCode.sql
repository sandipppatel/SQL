CREATE PROCEDURE [usp_I_CandidateRegistrationCode]
	-- =============================================
	-- Author		:SHAILESH DESAI
	-- Create date	: 28/01/2019
	-- Description	: insert CandidateRegistrationCodeTxn
	-- Parameters	: Exec [usp_I_CandidateRegistrationCode]	
	-- =============================================
	
	@CandidateID INT = 0,	
	@RegistrationCode VARCHAR(50) = NULL
AS
BEGIN
	BEGIN TRY
		INSERT INTO CandidateRegistrationCodeTxn
           (
		    CandidateID,
		    SchoolRegistrationCode			
			)	
     VALUES
           (
		    @CandidateID
		   ,@RegistrationCode
		   )
		             
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

