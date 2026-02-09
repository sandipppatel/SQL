

CREATE PROCEDURE [Usp_Service_InsertScheduleJobHistory] 
/*
	Author		:	Haresh 
	Update date	:	28-Aug-2014
	Description	:	Insert Records of EmailSchedule......
 	Parameters	:	Exec [Usp_Service_InsertScheduleJobHistory] null,null
*/
	@JobID int,
	@LastStatus	bit,
	@LastStatusText varchar(50)=NULL
AS
BEGIN
	BEGIN TRY
		--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		DECLARE  @JID int
		Select @JID = JobId  from ScheduleJob WITH(NOLOCK) Where JobType = @JobID;

		update ScheduleJob set LastRunTime=GETDATE(),LastStatus=@LastStatus
		where JobId=@JID
		INSERT INTO ScheduleJobHistory (
				JobId
				,StartTime
				,EndTime
				,[Status]
				)
			VALUES (
				@JID
				,GETDATE()
				,GETDATE()
				,@LastStatusText
				)
		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

