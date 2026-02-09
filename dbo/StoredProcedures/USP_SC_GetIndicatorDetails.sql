
CREATE PROCEDURE[USP_SC_GetIndicatorDetails]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	12/03/2021
-- Description:	To get indicator details
-- EXEC command	: Exec [USP_SC_GetIndicatorDetails] 1
-- =============================================
-- Add the parameters for the stored procedure here
@IndicatorScoreOutputID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT a.JobTitle,
		a.JobDescription,
		a.ZipCode,
		b.JAIScore,
		b.LAIScore
		--b.EAIScore 
		FROM IndicatorScoreInstance a WITH(NOLOCK) INNER JOIN IndicatorScoreOutput b WITH(NOLOCK)
		ON a.IndicatorScoreInstanceID = b.IndicatorScoreInstanceID
		WHERE b.IndicatorScoreOutputID = @IndicatorScoreOutputID
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

