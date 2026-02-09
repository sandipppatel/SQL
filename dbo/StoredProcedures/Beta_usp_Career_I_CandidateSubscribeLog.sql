CREATE PROCEDURE [Beta_usp_Career_I_CandidateSubscribeLog]
	-- =============================================
	-- Author		:SHAILESH DESAI
	-- Create date	: 15/05/2020
	-- Description	: insert Candidate Subscribe log
	-- Parameters	: Exec [usp_I_CandidateSubscribeLog]
	
	--Updated ON 22/7/2020--Fix the Login redirection when passqword is not known	
	-- =============================================
	
	@CandidateEmail varchar(255) = ''
	,@CompanyID INT = 0
AS
BEGIN
	BEGIN TRY

		  Declare @CandidateID INT=0;
		  SELECT @CandidateID=CandidateID From CandidateMaster WITH(NOLOCK) Where Email=@CandidateEmail

		DELETE CandidateFlag
		WHERE CandidateID = @CandidateID AND FlagID = 11

		INSERT INTO CandidateSubscribeLog
           (
		    CandidateID,
		    Date,
			CompanyID			
			)	
     VALUES
           (
		    @CandidateID
		   ,GETDATE()
		   ,@CompanyID
		   )
		  
		             
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

