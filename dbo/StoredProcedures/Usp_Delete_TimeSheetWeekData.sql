

CREATE PROCEDURE [Usp_Delete_TimeSheetWeekData]
	-- =============================================
	-- Author: Shailesh Desai
	-- Create date	: 07-12-2016
	-- Description	: Delete TimeSheetWeekData for individual 
	-- Parameters	: Exec [Usp_Delete_TimeSheetWeekData] @ClientHiringDocumentID=0
	-- =============================================
	 @QBTimesheetID	int = 0
	,@EmploymentMasterID int = 0
	,@Year int = 0
	,@WeekNo int  = 0
	,@PayRollID int = 0
	,@IsDeleted bit = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT
		IF Exists(Select 1 FROM QBTimesheetWorkedHours WHERE QBTimesheetID = @QBTimesheetID AND QBTPayRollTypeID = @PayRollID)
		BEGIN
			UPDATE [dbo].[QBTimesheetWorkedHours]
					   SET [IsDeleted] = @IsDeleted						  
					 WHERE  QBTimesheetID = @QBTimesheetID AND QBTPayRollTypeID = @PayRollID					

		END
		Exec USP_GetEmployeeWeeklyWorkedSummary @EmploymentMasterID,@Year,@WeekNo
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

