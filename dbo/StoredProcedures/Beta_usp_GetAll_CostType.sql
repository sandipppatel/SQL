


CREATE PROCEDURE [Beta_usp_GetAll_CostType]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 01-JUNE-2020
-- Description	: Get All CostType
-- =============================================
 
 @CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT CostTypeID
				,CostType
		FROM CostTypeMaster WITH(NOLOCK)
		WHERE CompanyID = @CompanyID
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

