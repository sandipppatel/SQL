

CREATE PROCEDURE [Beta_usp_Delete_RequirementComment]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: DELETE RequirementComment
-- Parameters	: Exec [usp_Delete_RequirementComment]  'Hello Comment' ,23, NULL, 28319
-- =============================================
-- Add the parameters for the stored procedure here		
		@RequirementCommentID INT=0
		,@RequirementID INT = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	 
		DELETE FROM RequirementComment WHERE RequirementCommentID=@RequirementCommentID
		EXEC Beta_Usp_Get_Requirement_Comment @RequirementID		
				
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

