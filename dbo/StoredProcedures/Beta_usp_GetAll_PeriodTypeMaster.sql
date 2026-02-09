


CREATE PROCEDURE [Beta_usp_GetAll_PeriodTypeMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 27-AUG-2019
-- Description	: Get All PeriodTypeMaster
-- =============================================
 
 @CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT PeriodTypeID,
				PeriodTypeText 
		FROM PeriodTypeMaster WITH(NOLOCK)
		WHERE CompanyID = @CompanyID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

