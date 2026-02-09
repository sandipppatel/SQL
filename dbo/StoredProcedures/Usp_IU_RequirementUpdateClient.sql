CREATE PROCEDURE [Usp_IU_RequirementUpdateClient]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 04-11-2015
-- Description	: Insert/update RequirementUpdateClient
-- Parameters	: Exec [usp_IU_RequirementUpdateClient]  null, 28319
-- =============================================
		@RequirementUpdateClientText  varchar(MAX) = null,
        @RequirementID int = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	If @RequirementUpdateClientText IS NOT NULL AND @RequirementUpdateClientText <> ''
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementUpdateClient  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementUpdateClient 
				   ( RequirementUpdateClientText 
				   ,RequirementID)
				VALUES
				   (@RequirementUpdateClientText
				   ,@RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementUpdateClient  SET RequirementUpdateClientText = @RequirementUpdateClientText
				   WHERE RequirementID = @RequirementID  
		END
	END
	ELSE
	BEGIN
		DELETE FROM RequirementUpdateClient  Where RequirementID = @RequirementID  
	END
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

