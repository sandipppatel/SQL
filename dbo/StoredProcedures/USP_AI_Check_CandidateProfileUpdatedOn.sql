
CREATE PROCEDURE [USP_AI_Check_CandidateProfileUpdatedOn]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 06-2-2025
-- Description : Check candidate in CandidateMAster
-- exec dbo.[USP_AI_Check_CandidateProfileUpdatedOn] @CandidateID=12345
-- ==============================================
--DECLARE
@CandidateID  INT =NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		
 SELECT 
       CASE 
           WHEN ProfileUpdatedOn >= DATEADD(MONTH, -3, GETDATE()) THEN 1 
           ELSE 0 
       END AS IsUpdated
FROM CandidateMaster
WHERE CandidateID = @CandidateID


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

