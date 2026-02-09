

CREATE PROCEDURE [Beta_usp_Delete_Schedule]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07-10-2016
	-- Description	: Get  SCHEDULE
	--Parameters	: Exec [usp_Delete_Schedule] 1
	-- =============================================
	@ScheduleID INT = NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		delete from ScheduleJob where ScheduleId=@ScheduleID
		delete from ScheduleDay where ScheduleId=@ScheduleID
		delete from ScheduleWeek where ScheduleId=@ScheduleID
		delete from ScheduleMonth where ScheduleId=@ScheduleID
		delete from Schedule where ScheduleId=@ScheduleID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

