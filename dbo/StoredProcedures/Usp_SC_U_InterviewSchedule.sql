

CREATE PROCEDURE [Usp_SC_U_InterviewSchedule]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	5/13/2022
-- Description:	To insert indicator score instance from sourceconnect
--Command : Exec Usp_SC_U_InterviewSchedule
-- =============================================
@starttime VARCHAR(100)  = NULL,
@endtime VARCHAR(100) = NULL,
@datetime datetime  = NULL,
@timezoneid int = 0,
@InterviewId int = 0,
@userid int = 0,
@InterviewAppeal int = 0,
@InterviewDetailID int = 0,
@InterviewResultID int = 0
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    -- Insert statements for procedure here
    BEGIN TRY

	  --declare @ID Int = 0;
	  --DECLARE @IDT AS DATETIME;
	  --DECLARE @IST AS varchar(100)= NULL;
	  --DECLARE @IET AS varchar(100)= NULL;
	  --Declare @SelectionId Int = 0;

        BEGIN TRANSACTION;

	 --   SET @IDT = [DBO].[UDF_SC_ConvertLocalToLocalByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @datetime, 111))));
		--SET @IST = FORMAT([DBO].[UDF_SC_ConvertLocalToLocalByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @datetime, 111) + ' ' + @datetime))), 'hh:mm tt', 'en-US');
		--SET @IET = FORMAT([DBO].[UDF_SC_ConvertLocalToLocalByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @datetime, 111) + ' ' + @datetime))), 'hh:mm tt', 'en-US');

		--  update InterviewDetail
		--   set 
  --          InterviewDateTime = @IDT,
		--    InterviewStartTime = @IST,
  --          InterviewEndTime = @IET,
		--	TimeZoneId=@timezoneid,
		--	InterviewAppeal = @InterviewAppeal
		--where InterviewID = @InterviewId and InterviewDetailID = @InterviewDetailID


		  update InterviewDetail
		   set 
              InterviewDateTime = @datetime,
		      InterviewStartTime = @starttime,
              InterviewEndTime = @endtime,
			  CandidateTimeZoneID=@timezoneid,
			  InterviewAppeal = @InterviewAppeal,
			  InterviewResultID = @InterviewResultID
		   where InterviewID = @InterviewId and InterviewDetailID = @InterviewDetailID

		--update InterviewMaster
		--set 
  --          InterviewDateTime = @datetime,
		--    InterviewStartTime = @starttime,
  --          InterviewEndTime = @endtime,
		--	InterviewAppeal = @InterviewAppeal
		--where InterviewID = @InterviewId

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

