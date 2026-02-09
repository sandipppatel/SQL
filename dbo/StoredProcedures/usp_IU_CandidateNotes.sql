

CREATE PROCEDURE [usp_IU_CandidateNotes]
-- =============================================
-- Author		: Sandip Patel	  
-- Create date	: 10-03-2017
-- Description	: Insert or update CandidateNotes for individual 
-- Parameters	: Exec [Usp_IU_CandidateNotes] 
-- =============================================
@CandidateID	INT = NULL
,@Notes VARCHAR(MAX)= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@Notes <> '' and @Notes is not null)
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM CandidateNotes WHERE CandidateID = @CandidateID)
			BEGIN
				INSERT INTO [dbo].CandidateNotes 
				    (
					CandidateID
					,Notes
					)
				VALUES 
					(
					   @CandidateID
					   ,@Notes
					)

				SET @ID = IDENT_CURRENT('CandidateNotes')
			END
			ELSE
			BEGIN
				UPDATE [dbo].CandidateNotes
				    SET Notes = @Notes
				WHERE CandidateID = @CandidateID

				
			END
		END
		ELSE IF EXISTS(SELECT 1 FROM  CandidateNotes with(NOLOCK) WHERE CandidateID = @CandidateID )
		  BEGIN

			 DELETE FROM  CandidateNotes WHERE CandidateID = @CandidateID

		  END

		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

