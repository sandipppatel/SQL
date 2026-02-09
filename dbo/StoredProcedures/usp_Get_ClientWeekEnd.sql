CREATE PROCEDURE [usp_Get_ClientWeekEnd]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 18-06-2018
-- Description	: Get WeekEnd based on Client. 
-- Parameters	: Exec [usp_Get_ClientWeekEnd] 23
-- =============================================

--Declare 
	@ClientID INT = 0	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT DayName AS Weekend 
		FROM dbo.UDF_GetClientStartWeekDays(@ClientID)
		Where ID = 1

	SET NOCOUNT OFF;

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

