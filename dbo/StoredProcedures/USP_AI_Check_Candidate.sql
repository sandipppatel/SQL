
CREATE PROCEDURE [USP_AI_Check_Candidate]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 31-1-2025
-- Description : Check candidate in AIDataLake.DBO.CandidateInformationMetaData 
-- exec dbo.[USP_AI_Check_Candidate]
-- ==============================================
--DECLARE
@CandidateID  INT =NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		
SELECT CASE 
    WHEN EXISTS (
        SELECT 1 
        FROM AIDataLake.DBO.CandidateInformationMetaData WITH (NOLOCK) 
        WHERE CandidateID = @CandidateID
    ) THEN 1 
    ELSE 0 
END AS CandidateExistsFlag

		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

