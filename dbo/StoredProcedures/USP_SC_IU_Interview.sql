

CREATE PROCEDURE [USP_SC_IU_Interview]

/*          
Author  : Sunil Patel          
Created On : 20th May 2022          
Description : [USP_SC_IU_Interview]          
Parameters : EXEC  [dbo].[USP_SC_IU_Interview]              
*/
@InterviewID INT = 0,
@InterviewAppeal INT = 0,
@InterviewType INT = 0,
@InterviewResultID INT = 0,
@InterviewMeetingPurposeID INT = NULL,
@Notes VARCHAR(MAX) = NULL,
@MeetingName VARCHAR(250) = NULL,
@Attendees VARCHAR(1000) = NULL,
@RequirementID INT = 0,
@SelectionID INT = 0,
@VideoLink VARCHAR(1000) = 'skype.com',
@TimeZoneId AS INT = 0,
@Duration VARCHAR(20) = NULL,
@ClientHiringManagerID INT = 0,
@UserID INT = NULL,
@AddressID INT = NULL,
 @CompanyID INT = 1,
@dtTable TT_SC_InterviewScheduleType READONLY
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED          
		SET NOCOUNT ON;
		DECLARE @ID INT = 0;
		DECLARE @IntID INT = @InterviewID;
		DECLARE @MultipleSelectionID INT = 0;
		--BEGIN TRAN;          
		--DECLARE @AID INT = 0;          
		DECLARE @InterviewDateTime DATETIME = NULL;
		DECLARE @InterviewDetailID INT = 0;



		--INSERT NOT EXIST USERID          
		----IF NOT EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = (SELECT TOP 1 UserEmail from TalentArbor.dbo.UserMaster WITH(NOLOCK) where UserId=@UserID))          
		----BEGIN          
		---- DECLARE @UserRoleID INT=40 --Employer --check based on production if           
		---- INSERT INTO UserMaster(UserEmail,Password,RoleID,DisplayuserName,IsActive,IsRemote,IsCallScriptEnabled,LocationID,CompanyID)          
		---- SELECT UserEmail,Password,@UserRoleID,DisplayuserName,IsActive,IsRemote,IsCallScriptEnabled,LocationID,CompanyID from TalentArbor.dbo.UserMaster WITH(NOLOCK) where UserId=@UserID          
		---- SET @UserID = IDENT_CURRENT('UserMaster');           
		----END          
		----ELSE          
		----BEGIN          
		---- SET @UserID = (SELECT TOP 1 UserId FROM UserMaster WITH(NOLOCK)  WHERE UserEmail = (SELECT TOP 1 UserEmail from TalentArbor.dbo.UserMaster WITH(NOLOCK)  where UserId=@UserID))          
		----END           

		IF (@ClientHiringManagerID = 0)
		BEGIN
			SET @ClientHiringManagerID = NULL
		END

		EXEC [dbo].[USP_SC_IU_MultipleSelection] 0
												,5
												,@UserID
												,@SelectionID
												,@CompanyID
												,@MultipleSelectionID OUTPUT;



		SET @InterviewDateTime = (SELECT TOP 1
				InterviewDateTime
			FROM @dtTable
			WHERE id = 1)

		IF (@InterviewDateTime IS NOT NULL
			AND @InterviewDateTime <> '')
		BEGIN
			IF NOT EXISTS (SELECT
						1
					FROM InterviewTXN WITH (NOLOCK)
					WHERE MultipleSelectionID = @MultipleSelectionID)
			BEGIN
				IF (NOT EXISTS (SELECT
							1
						FROM dbo.InterviewMaster
						WHERE InterviewID = @InterviewID)
					)
				BEGIN
					INSERT INTO [dbo].InterviewMaster (MeetingName,
					InterviewAppeal,
					InterviewType,
					InterviewDateTime,
					InterviewResultID,
					Duration,
					ClientHiringManagerID,
					InterviewMeetingPurposeID,CompanyID)
						VALUES (@MeetingName, @InterviewAppeal, @InterviewType, @InterviewDateTime, @InterviewResultID, @Duration, @ClientHiringManagerID, @InterviewMeetingPurposeID,@CompanyID);
					SET @ID = IDENT_CURRENT('InterviewMaster');
					IF (@ID <> 0)
					BEGIN
						INSERT INTO [dbo].InterviewTxn (MultipleSelectionID,
						InterviewID,CompanyID)
							VALUES (@MultipleSelectionID, @ID, @CompanyID);
					END;
				END;
				ELSE
				BEGIN
					IF (@InterviewID <> 0)
					BEGIN
						INSERT INTO [dbo].InterviewTxn (MultipleSelectionID,
						InterviewID,CompanyID)
							VALUES (@MultipleSelectionID, @InterviewID,@CompanyID);
					END;
					UPDATE [dbo].InterviewMaster
					SET MeetingName = @MeetingName
					   ,InterviewAppeal = @InterviewAppeal
					   ,InterviewType = @InterviewType
					   ,InterviewDateTime = @InterviewDateTime
					   ,InterviewResultID = @InterviewResultID
					   ,Duration = @Duration
					   ,ClientHiringManagerID = @ClientHiringManagerID
					   ,InterviewMeetingPurposeID = @InterviewMeetingPurposeID
					   ,CompanyID = @CompanyID
					--,InterviewStartTime = @InterviewStartTime          
					--,InterviewEndTime = @InterviewEndTime          
					WHERE InterviewID = @InterviewID;
					SET @ID = @InterviewID;
				END;
			END;
			ELSE
			BEGIN
				SELECT
					@InterviewID = InterviewID
				FROM InterviewTXN WITH (NOLOCK)
				WHERE MultipleSelectionID = @MultipleSelectionID;
				UPDATE [dbo].InterviewMaster
				SET MeetingName = @MeetingName
				   ,InterviewAppeal = @InterviewAppeal
				   ,InterviewType = @InterviewType
				   ,InterviewDateTime = @InterviewDateTime
				   ,InterviewResultID = @InterviewResultID
				   ,Duration = @Duration
				   ,ClientHiringManagerID = @ClientHiringManagerID
				   ,InterviewMeetingPurposeID = @InterviewMeetingPurposeID
				   ,CompanyID = @CompanyID
				--,InterviewStartTime = @InterviewStartTime          
				--,InterviewEndTime = @InterviewEndTime          
				WHERE InterviewID = @InterviewID;
				SET @ID = @InterviewID;
			END;
		END;
		IF (@ID <> 0)
		BEGIN
			SET @InterviewID = @ID;

			IF (NOT EXISTS (SELECT
						1
					FROM [dbo].InterviewNotes WITH (NOLOCK)
					WHERE InterviewID = @InterviewID)
				)
			BEGIN
				IF (@Notes IS NOT NULL)
				BEGIN
					INSERT INTO [dbo].InterviewNotes (Notes,
					InterviewID, CompanyID)
						VALUES (@Notes, @ID, @CompanyID);
				END;
			END;
			ELSE
			BEGIN
				UPDATE [dbo].InterviewNotes
				SET Notes = @Notes
				   ,InterviewID = @ID
				WHERE InterviewID = @InterviewID;
			END;


			--Interview Location           
			IF NOT EXISTS (SELECT
						1
					FROM InterviewLocation WITH (NOLOCK)
					WHERE InterviewID = @InterviewID)
				AND @AddressID > 0
			BEGIN
				INSERT INTO InterviewLocation (AddressID, InterviewID, CompanyID)
					VALUES (@AddressID, @InterviewID, @CompanyID)
			END
			ELSE
			IF (@AddressID > 0)
			BEGIN
				UPDATE InterviewLocation
				SET AddressID = @AddressID
				WHERE InterviewID = @InterviewID
			END

			EXEC USP_SC_IU_InterviewDetail @ID
										  ,@MeetingName
										  ,@InterviewAppeal
										  ,@InterviewType
										  ,@InterviewDateTime
										  ,@InterviewResultID
										  ,@Notes
										  ,@UserID
										  ,@VideoLink
										  ,@Duration
										  ,@ClientHiringManagerID
										  ,@TimeZoneId
										  ,@InterviewMeetingPurposeID
										  ,@CompanyID
										  ,@InterviewDetailID OUTPUT;

			--insert or update into InterviewAttendeesTxn          
			DECLARE @tblAttendees AS TABLE (
				id INT
			   ,data INT
			)
			INSERT INTO @tblAttendees (id, data)
				SELECT
					id
				   ,data
				FROM dbo.split(@Attendees, ',')




			--DELETE FROM InterviewAttendeesTxn WHERE ClientHiringManagerID          
			--NOT IN(SELECT Data FROM @tblAttendees )          
			--AND InterviewID=@InterviewID AND InterviewDetailID = @InterviewDetailID          

			INSERT INTO InterviewAttendeesTxn (ClientHiringManagerID, InterviewID, InterviewDetailID)
				SELECT
					data
				   ,@InterviewID
				   ,@InterviewDetailID
				FROM @tblAttendees
				WHERE data NOT IN (SELECT
						ClientHiringManagerID
					FROM InterviewAttendeesTxn
					WHERE InterviewID = @InterviewID
					AND InterviewDetailID = @InterviewDetailID)
				AND data > 0
			--end of insert or update          



			EXEC USP_SC_IU_InterviewTimeSlotTxn @ID
											   ,@TimeZoneId
											   ,@InterviewDetailID
											   ,@InterviewMeetingPurposeID
											   ,@dtTable

		END;

		SELECT
			@ID AS 'InterviewID'
		   ,@InterviewDetailID AS 'InterviewDetailID';

		--IF (@IntID = 0)          
		--BEGIN          
		--UPDATE [dbo].[SingleSelection] SET ActionID = 5 WHERE SelectionID = @SelectionID          


		--EXEC Usp_SC_IU_InterviewMeetingRequest @ID,@UserID,0,1,1,NULL,1          
		--END          

		EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
												,'Interview - In Progress'
												,@UserID
												,@Notes;


		UPDATE [dbo].[SingleSelection]
		SET ActionID = 5
		WHERE SelectionID = @SelectionID
		EXEC Usp_SC_IU_InterviewMeetingRequest @ID
											  ,@UserID
											  ,0
											  ,1
											  ,@CompanyID
											  ,NULL
											  ,1


		--   COMMIT TRAN;          
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	-- ROLLBACK TRAN;          
	END CATCH;
END;

GO

