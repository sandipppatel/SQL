
CREATE PROCEDURE [USP_SC_IU_RequirementSkill]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 19th May 2022
-- Description: Insert/update RequirementSkill
-- Parameters	: Exec [USP_SC_IU_RequirementSkill]  null,  28316
-- =============================================
-- Add the parameters for the stored procedure here		
@Skills  varchar(1000) = null,
@RequirementID int = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	IF (@Skills IS NOT NULL OR @Skills <> '')
	BEGIN	
		IF NOT EXISTS (SELECT 1 FROM RequirementSkill  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementSkill 
				   (Skills,RequirementID)
				VALUES
				   (@Skills
				   ,@RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementSkill  SET Skills = @Skills
				   WHERE RequirementID = @RequirementID  
		END
	END
	ELSE 
	BEGIN
		DELETE FROM RequirementSkill WHERE RequirementID = @RequirementID  
	END		
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

