

CREATE PROCEDURE [Usp_SC_IU_Interview_From_Calendar]

--Author		: Haresh Kyada
--Created On	: 06/01/2022
--Description	: [Usp_SC_IU_Interview_From_Calendar]
--Parameters	: EXEC  [dbo].[Usp_SC_IU_Interview_From_Calendar]				

@InterviewID INT = 0,
@InterviewAppeal INT = 0,
@InterviewType INT = 0,
@InterviewResultID INT = 0,
@InterviewComment VARCHAR(MAX) = NULL,
@Notes VARCHAR(MAX) = NULL,
@MeetingName VARCHAR(250)=NULL,
@InterviewMeetingPurposeID INT =NULL,
@Attendees VARCHAR(1000)=NULL,
@InterviewDetailID INT = 0,
@VideoLink VARCHAR(1000) = '',
@TimeZoneId AS INT = 0,
@Duration VARCHAR(20) = NULL,
@ClientHiringManagerID INT = NULL,
@UserID INT = NULL,
@AddressID INT=NULL,
@dtTable TT_SC_InterviewScheduleType  READONLY
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON;
		DECLARE @ID INT = 0;
		DECLARE @IntID INT = @InterviewID;
		DECLARE @InterviewDateTime DATETIME = NULL;
		
		IF @ClientHiringManagerID=0
			BEGIN
				SET @ClientHiringManagerID=NULL
			END		
		DECLARE @SPUserID INT=0
		SELECT @SPUserID=UserID FROM UserMaster WHERE UserEmail IN(SELECT UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserID=@UserID)
		
		SET @InterviewDateTime = (SELECT TOP 1 InterviewDateTime FROM @dtTable WHERE ID = 1) 
		
		IF (@InterviewAppeal=2)
			BEGIN
				UPDATE [dbo].InterviewMaster
				SET 
					InterviewMeetingPurposeID=@InterviewMeetingPurposeID
				   ,MeetingName=@MeetingName
				   ,InterviewAppeal = @InterviewAppeal
				   ,InterviewType = @InterviewType
				   ,InterviewResultID = @InterviewResultID
				   ,ClientHiringManagerID = @ClientHiringManagerID
				   ,InterviewComment=@InterviewComment						   					   
				WHERE InterviewID = @InterviewID;
			END
		ELSE IF (@InterviewDateTime IS NOT NULL AND @InterviewDateTime <> '' AND @InterviewID>0)			
				BEGIN
					UPDATE [dbo].InterviewMaster
					SET 
						InterviewMeetingPurposeID=@InterviewMeetingPurposeID
					   ,MeetingName=@MeetingName
					   ,InterviewAppeal = @InterviewAppeal
					   ,InterviewType = @InterviewType
					   ,InterviewDateTime = @InterviewDateTime
					   ,InterviewResultID = @InterviewResultID
					   ,Duration = @Duration		   
					   ,ClientHiringManagerID = @ClientHiringManagerID
					   ,InterviewComment=@InterviewComment						   					   
					WHERE InterviewID = @InterviewID;
				END
			
			SET @ID = @InterviewID;
				
		IF NOT EXISTS (SELECT 1 FROM [dbo].InterviewNotes WITH (NOLOCK) WHERE InterviewID = @InterviewID) AND @Notes IS NOT NULL
			BEGIN
				INSERT INTO [dbo].InterviewNotes (Notes,InterviewID)
				VALUES (@Notes, @ID);
			END				
		ELSE
			BEGIN
				UPDATE [dbo].InterviewNotes
				SET Notes = @Notes
					,InterviewID = @ID
				WHERE InterviewID = @InterviewID;
			END

		--Interview Location 
		IF NOT EXISTS(Select 1 FROM InterviewLocation WITH(NOLOCK) WHERE InterviewID = @InterviewID) AND @AddressID>0
			BEGIN
				INSERT INTO InterviewLocation(AddressID,InterviewID,CompanyID)
				VALUES(@AddressID,@InterviewID,1)
			END
		ELSE IF(@AddressID>0)
			BEGIN
				Update InterviewLocation SET AddressID=@AddressID WHERE InterviewID = @InterviewID
			END

		--insert or update into InterviewAttendeesTxn
		DECLARE @tblAttendees AS TABLE(id int,data int)
		INSERT INTO @tblAttendees (ID,data) 
		SELECT id,data FROM dbo.split(@Attendees,',')

		DELETE FROM InterviewAttendeesTxn WHERE ClientHiringManagerID
		NOT IN(SELECT Data FROM @tblAttendees )
		AND InterviewID=@InterviewID

		INSERT INTO InterviewAttendeesTxn(ClientHiringManagerID,InterviewID,InterviewDetailID)
		SELECT Data,@InterviewID,@InterviewDetailID FROM @tblAttendees
		WHERE Data NOT IN(SELECT ClientHiringManagerID FROM InterviewAttendeesTxn WHERE InterviewID=@InterviewID)
		AND data>0
		--end of insert or update

		
		--insert into Interview Details

		DECLARE @IDT AS DATETIME; 
		
		---- Convert date-time to EST timezone
		SET @IDT = [DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneId, 15, CONVERT(datetime, (CONVERT(NVARCHAR(10), @InterviewDateTime, 111))));
		
		IF (NOT EXISTS (SELECT 1 FROM dbo.InterviewDetail WITH (NOLOCK) WHERE InterviewDetailID = @InterviewDetailID))
			BEGIN
				IF (@InterviewDateTime IS NOT NULL)
					BEGIN
						INSERT INTO [dbo].InterviewDetail (InterviewID,				
						InterviewAppeal,
						InterviewType,
						InterviewDateTime,				
						Notes,				
						InterviewResultID,				
						UserID,				
						VideoUrl,
						Duration,				
						TimeZoneId,
						ClientHiringManagerID,InterviewMeetingPurposeID,MeetingName)
							VALUES (@InterviewID, @InterviewAppeal, @InterviewType, @IDT,  @Notes, @InterviewResultID,@SPUserID,@VideoLink,@Duration, @TimeZoneId,@ClientHiringManagerID,@InterviewMeetingPurposeID,@MeetingName);
			
						SET @InterviewDetailID = IDENT_CURRENT('InterviewDetail');			
					END;
			END;
		ELSE
			BEGIN
				IF (@InterviewAppeal=2)
					BEGIN
						UPDATE InterviewDetail
							SET [InterviewID] = @InterviewID
							   ,[InterviewAppeal] = @InterviewAppeal
							   ,[InterviewType] = @InterviewType
							   ,[Notes] = @Notes			 
							   ,[InterviewResultID] = @InterviewResultID			   
							   ,[UserID] = @SPUserID
							   ,ClientHiringManagerID = @ClientHiringManagerID
							   ,InterviewMeetingPurposeID = @InterviewMeetingPurposeID
							   ,MeetingName=@MeetingName
							   ,VideoUrl = @VideoLink
							WHERE InterviewDetailID = @InterviewDetailID;
					END
				ELSE
					BEGIN
						UPDATE InterviewDetail
							SET [InterviewID] = @InterviewID
								,[InterviewAppeal] = @InterviewAppeal
								,[InterviewType] = @InterviewType
								,[InterviewDateTime] = @IDT
								,[Notes] = @Notes			 
								,[InterviewResultID] = @InterviewResultID			   
								,[UserID] = @SPUserID
								,[Duration] = @Duration
								,ClientHiringManagerID = @ClientHiringManagerID
								,TimeZoneId = @TimeZoneId
								,InterviewMeetingPurposeID = @InterviewMeetingPurposeID
							    ,MeetingName=@MeetingName
								,VideoUrl = @VideoLink
							WHERE InterviewDetailID = @InterviewDetailID;
					END
			END

			DECLARE @SlotCnt INT
			SELECT @SlotCnt=COUNT(0) FROM @dtTable
			IF (@SlotCnt>0)
				BEGIN
					EXEC USP_SC_IU_InterviewTimeSlotTxn @ID,@TimeZoneId,@InterviewDetailID,@InterviewMeetingPurposeID,@dtTable
				END
		
		SELECT @InterviewID;
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;	
	END CATCH;
END;

GO

