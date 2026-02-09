

-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: DELETE RequirementSearchString
-- Parameters	: Exec [usp_Delete_RequirementSearchString]
-- =============================================
CREATE PROCEDURE [Beta_usp_Delete_RequirementSearchString]
		@RequirementSearchStringID INT = 0
		,@RequirementID INT=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DELETE FROM RequirementSearchString WHERE RequirementSearchStringID=@RequirementSearchStringID
		EXEC Beta_Usp_Get_Requirement_Keywords @RequirementID				

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

