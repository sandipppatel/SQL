CREATE PROCEDURE [Usp_IU_RequirementMarketingNote]
-- =============================================
-- Author:		Sandip Patel
-- Create date: 04-11-2015
-- Description: Insert/update RequirementMarketingNote
-- Parameters	:	Exec [usp_IU_RequirementMarketingNote] null,28316 
-- =============================================
-- Add the parameters for the stored procedure here		
	   @RequirementMarketingNoteText	VARCHAR(MAX) = NULL ,
        @RequirementID INT = 0,
	   @ViewID INT  = NULL 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF @ViewID = 0 
	   BEGIN
		  SET @ViewID = NULL
	   END

	IF (@RequirementMarketingNoteText IS NOT NULL AND @RequirementMarketingNoteText <> '')
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementMarketingNote  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementMarketingNote 
				   (RequirementMarketingNoteText
				   ,RequirementID
				   ,ViewID)
				VALUES
				   (@RequirementMarketingNoteText
				   ,@RequirementID
				   ,@ViewID)
		END
		ELSE
		BEGIN
			UPDATE RequirementMarketingNote  SET RequirementMarketingNoteText = @RequirementMarketingNoteText
				    , ViewID = @ViewID
				   WHERE RequirementID = @RequirementID  
		END
	END
	ELSE
	BEGIN
		DELETE FROM RequirementMarketingNote  WHERE RequirementID = @RequirementID  
	END
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

