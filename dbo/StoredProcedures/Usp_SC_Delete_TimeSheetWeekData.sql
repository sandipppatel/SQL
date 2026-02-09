


CREATE PROCEDURE [Usp_SC_Delete_TimeSheetWeekData]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 18/04/2023
	-- Description	: Delete TimeSheetWeekData for individual 
	-- Parameters	: Exec [Usp_SC_Delete_TimeSheetWeekData] @ClientHiringDocumentID=0
	-- =============================================
	 @TimesheetID	int = 0
	,@PayRollID int = 0
	,@IsDeleted bit = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(Select 1 FROM QBTimesheetWorkedHours WITH(NOLOCK)
			WHERE QBTimesheetID = @TimesheetID AND QBTPayRollTypeID = @PayRollID)
			BEGIN
				UPDATE [dbo].[QBTimesheetWorkedHours]
						   SET [IsDeleted] = @IsDeleted						  
						 WHERE  QBTimesheetID = @TimesheetID AND QBTPayRollTypeID = @PayRollID					

			END
		SELECT 1
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

