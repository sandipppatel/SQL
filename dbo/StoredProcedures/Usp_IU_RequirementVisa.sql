-- =============================================
-- Author		: Sandip Patel
-- Create date	: 04-11-2015
-- Description	: Insert/update RequirementVisa
-- Parameters	: Exec [usp_IU_RequirementVisa]  2, 28319
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementVisa]
	-- Add the parameters for the stored procedure here		
		@VisaID int = 0,
        @RequirementID int = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	If @VisaID <> 0 
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementVisa  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementVisa 
				   (VisaID
				   ,RequirementID)
				VALUES
				   (@VisaID
				   ,@RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementVisa  SET VisaID = @VisaID
				   WHERE RequirementID = @RequirementID  
		END
	END
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

