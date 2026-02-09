


CREATE PROCEDURE [Beta_usp_GetAll_SeverityType]
-- =============================================
-- Author		: Riyaz
-- Create date	: 4-14-2016
-- Description	: Get All Record of dbo.SeverityType
-- =============================================
 -- Parameters for SeverityType table

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	SELECT * FROM SeverityTypeMaster WITH(NOLOCK)
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

