CREATE PROCEDURE [Usp_Service_RequirementPriorityAlert]
/*
	Author: Haresh 
	Created On : 29-08-2015
	Decription : Return the Requirment Priority Alert...
	Parameters : Exec [Usp_Service_RequirementPriorityAlert] 
*/
AS
BEGIN
	BEGIN TRY
--		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		
		SELECT '1' as PriorityAlert
				
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

