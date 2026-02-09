CREATE PROCEDURE [usp_GetAll_PeriodTypeMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 11-12-2017
-- Description	: Get All PeriodTypeMaster
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT PeriodTypeID,
				PeriodTypeText 
		FROM PeriodTypeMaster
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

