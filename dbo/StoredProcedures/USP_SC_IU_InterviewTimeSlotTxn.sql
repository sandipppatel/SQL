

CREATE PROCEDURE [USP_SC_IU_InterviewTimeSlotTxn]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 20th May 2022
-- Description: Insert/update InterviewTimeSlotTxn
-- Parameters	:	Exec [USP_SC_IU_InterviewTimeSlotTxn]  @dtTable
-- =============================================
-- Add the parameters for the stored procedure here	
@InterviewID INT = 0,	
@TimeZoneId AS INT = 0,
@InterviewDetailID INT = 0,
@InterviewMeetingPurposeID INT =NULL,
@dtTable TT_SC_InterviewScheduleType  READONLY
AS
	BEGIN
		BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @InterviewDateTime   DATETIME    = NULL
		DECLARE @InterviewStartTime   NVARCHAR(8)    = NULL
		DECLARE @InterviewEndTime     NVARCHAR(8)    = NULL
		DECLARE @InterviewStartTime_DT   VARCHAR(8)    = NULL
		DECLARE @InterviewEndTime_DT     VARCHAR(8)    = NULL		
		DECLARE @InterviewTimeSlotTxnID    INT 
		
		--TODO : UserTypeID needs to pass from code.
		DECLARE @UserTypeID AS INT = 4 -- By Default Employer on scheduling interview from employer login

		DECLARE  @min INT = 1  
		DECLARE @max INT
		SELECT @max = COUNT(0) FROM @dtTable

		--Remove InterviewTimeSlotTxn
		DELETE FROM InterviewTimeSlotTxn
						WHERE InterviewID = @InterviewID
						AND InterviewTimeSlotTxnID NOT IN (SELECT InterviewTimeSlotTxnID FROM @dtTable)

		WHILE (@min<=@max)
		BEGIN

		SET @InterviewDateTime = (SELECT InterviewDateTime FROM @dtTable WHERE  ID = @min)
		SET @InterviewStartTime_DT = (SELECT InterviewStartTime FROM @dtTable WHERE   ID = @min)
		SET @InterviewEndTime_DT = (SELECT InterviewEndTime FROM @dtTable WHERE   ID = @min)			
		SET @InterviewTimeSlotTxnID = (SELECT InterviewTimeSlotTxnID FROM @dtTable WHERE   ID = @min)	


		SET @InterviewDateTime = [DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111) + ' ' + @InterviewStartTime_DT)));
		SET @InterviewStartTime = FORMAT([DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111) + ' ' + @InterviewStartTime_DT))), 'hh:mm tt', 'en-US');
		SET @InterviewEndTime = FORMAT([DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111) + ' ' + @InterviewEndTime_DT))), 'hh:mm tt', 'en-US');


			IF(@InterviewStartTime IS NOT NULL
			OR @InterviewStartTime <> '')
			AND (@InterviewEndTime IS NOT NULL
				OR @InterviewEndTime <> '')
				BEGIN                    
					IF NOT EXISTS
					(
						SELECT 1
						FROM InterviewTimeSlotTxn WITH (nolock)
						WHERE InterviewID = @InterviewID
						AND InterviewTimeSlotTxnID = @InterviewTimeSlotTxnID 
					)
						BEGIN
							INSERT INTO InterviewTimeSlotTxn
							(
							InterviewDateTime,
							InterviewStartTime,
							InterviewEndTime,                             
							InterviewID,
							UserTypeID,
							InterviewDetailID,
							InterviewMeetingPurposeID,
							IsActive                                                          
							)
							VALUES
							(@InterviewDateTime,
							@InterviewStartTime,
							@InterviewEndTime,                            
							@InterviewID,
							@UserTypeID,
							@InterviewDetailID,
							@InterviewMeetingPurposeID,
							1                                        
							);
						END;
					ELSE
						BEGIN
							UPDATE InterviewTimeSlotTxn
							SET
								InterviewDateTime = @InterviewDateTime,
								InterviewStartTime = @InterviewStartTime,
								InterviewEndTime = @InterviewEndTime,
								UserTypeID =  @UserTypeID,
								InterviewDetailID = @InterviewDetailID,
								InterviewMeetingPurposeID = @InterviewMeetingPurposeID                                                                  
							WHERE InterviewID =@InterviewID 
							AND InterviewTimeSlotTxnID = @InterviewTimeSlotTxnID;
						END;
				END;             
				SET @min=@min+1		
		END
		END TRY
		BEGIN CATCH
			EXEC dbo.uspErrorHandling;
		END CATCH;
	END;

GO

