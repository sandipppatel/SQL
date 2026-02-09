
-- =============================================
-- Author:		Aravindhan. R
-- Create date: 03-11-2021
-- Description:	Delete  survey section Master 
-- =============================================
CREATE PROCEDURE [Usp_SC_Delete_SurveySectionTxn] 	
@SurveySectionMasterId AS INT = 0
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
		DELETE FROM SurveySectionMaster  WHERE SurveySectionMasterId = @SurveySectionMasterId;
		SELECT 1;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;

    
END

GO

