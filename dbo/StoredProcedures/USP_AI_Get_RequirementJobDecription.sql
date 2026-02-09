CREATE PROCEDURE [USP_AI_Get_RequirementJobDecription] 
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 10-08-2023
-- Description : Get Requirement Job Dicription 
--==============================================
--DECLARE
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		--SELECT Distinct RM.RequirementID, RM.RequirementJobDescription FROM RequirementMaster RM WITH (NOLOCK) 
		--INNER JOIN RequirementSearchString RSS WITH (NOLOCK) on RM.RequirementID=RSS.RequirementID
		--INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) on RM.RequirementID=RST.RequirementID
		--WHERE RSS.USERID<>2600 AND RST.StatusID =1


		SELECT DISTINCT RM.RequirementID, RM.RequirementJobDescription 
		FROM RequirementMaster RM WITH (NOLOCK) 
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
		WHERE RST.StatusID = 1 AND (RM.RequirementJobDescription <>' ' OR RM.RequirementJobDescription IS NOT NULL )
		AND NOT EXISTS (
			SELECT 1
			FROM RequirementSearchString RSS WITH (NOLOCK)
			WHERE RM.RequirementID = RSS.RequirementID AND RSS.USERID = 2602
			)	

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

