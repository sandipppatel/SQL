
CREATE PROCEDURE [Usp_SC_GetWeekNames_ByClient]
@Year int = 0,
@ClientID int = 0
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-04-2022
-- Description:	Get Week Names by Client
-- EXEC Usp_SC_GetWeekNames_ByClient 2023, 110
-- =============================================
AS 
BEGIN TRY
	SET NOCOUNT ON;
		Declare @SNo int = 0 , @ENo int = 6, @DayName Varchar(15) = '';
		
				SET @DayName = (SELECT DayName FROM DBO.UDF_SC_GetClientStartWeekDays(@ClientID) WHERE ID  = 1)
				select @DayName
			
	SET NOCOUNT OFF; 
 END TRY
BEGIN CATCH			 
	EXEC dbo.Usperrorhandling;
END CATCH;

GO

