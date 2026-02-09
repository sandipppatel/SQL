

CREATE PROCEDURE [USP_SC_U_TimeSlotAvailabilityByCandidate]
-- =============================================
-- Author:		Aravindhan R
-- Create date: 30 May 2022
-- Description: Update Timeslot Txn Table with candidate submitted Availability
-- Parameters	:	Exec USP_SC_U_TimeSlotAvailabilityByCandidate  @dtTable
/* Update History : 
Included Interview Detail ID and Meeting Purpose ID Parameter to insert in InterviewTimeSlotTxn 
on 28-Jul-2022 By Aravindhan.R
*/
/* Update History : 
Added Candidate TimeZone Id to interview Detail Table
on 03-Aug-2022 By Aravindhan.R
*/
-- =============================================
-- Add the parameters for the stored procedure here	
@InterviewID INT = 0,	
@TimeZoneId AS INT = 0,
@UserTypeId AS INT = 0,
@InterviewMeetingPurposeID AS INT = 0,
@InterviewDetailID AS INT = 0,
@CandidateTimeZoneID AS INT = 0,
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
		
		
		DECLARE  @min INT = 1  
		DECLARE @max INT
		SELECT @max = COUNT(0) FROM @dtTable

		IF  EXISTS
					(
						SELECT 1
						FROM InterviewTimeSlotTxn WITH (nolock)
						WHERE InterviewID = @InterviewID AND InterviewDetailID = @InterviewDetailID)
						BEGIN
							UPDATE InterviewTimeSlotTxn
							SET
								IsActive = 0								                                                                
							WHERE InterviewID =@InterviewID AND InterviewDetailID = @InterviewDetailID
							
						END; 
						
						
						IF  EXISTS(
						SELECT 1 FROM InterviewDetail WITH (nolock)						
							WHERE  InterviewDetailID = @InterviewDetailID)
						BEGIN
							UPDATE InterviewDetail
							SET
								CandidateTimeZoneID = @CandidateTimeZoneID							                                                                
							WHERE  InterviewDetailID = @InterviewDetailID
							
						END;   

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
							UserTypeId,
							IsActive,
							InterviewMeetingPurposeID,
							InterviewDetailID                             
							)
							VALUES
							(@InterviewDateTime,
							@InterviewStartTime,
							@InterviewEndTime,                            
							@InterviewID,
							@UserTypeId,
							1,
							@InterviewMeetingPurposeID,
							@InterviewDetailID                             
							);
						END;
					
				END;             
				SET @min=@min+1		
		END
		SELECT 1;
			
		END TRY
		BEGIN CATCH
			EXEC dbo.uspErrorHandling;
		END CATCH;
	END;

GO

