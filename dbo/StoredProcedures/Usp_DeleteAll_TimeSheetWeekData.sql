

CREATE PROCEDURE [Usp_DeleteAll_TimeSheetWeekData]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 09-03-2017
	-- Description	: Delete All TimeSheetWeekData for individual 
	-- Parameters	: Exec [Usp_DeleteAll_TimeSheetWeekData] 
	-- =============================================
	 @QBTimesheetID	int = 0	
	,@IsDeleted bit = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(Select 1 FROM QBTimesheetWorkedHours WHERE QBTimesheetID = @QBTimesheetID)
		BEGIN
			UPDATE [dbo].[QBTimesheetWorkedHours]
					   SET [IsDeleted] = @IsDeleted						  
					 WHERE  QBTimesheetID = @QBTimesheetID
					 SET @ID = @QBTimesheetID
		END

		SELECT @ID
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

