

CREATE PROCEDURE [Usp_SC_Delete_CandidateNotes] 
-- =============================================
-- Author:		Aravindhan.R
-- Create date: 12-Jul-2022
-- Description:	Delete CandidateNotes
-- EXEC Usp_SC_Delete_CandidateNotes ''
-- =============================================
@CandidateNoteIds varchar(max)
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
		  DECLARE @DelStatement VARCHAR(MAX)
		  SET @DelStatement = 'DELETE FROM CandidateNotes  WHERE CandidateNotesID in ('+@CandidateNoteIds+')'
		  EXEC(@DelStatement)		
		  SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;

    
END

GO

