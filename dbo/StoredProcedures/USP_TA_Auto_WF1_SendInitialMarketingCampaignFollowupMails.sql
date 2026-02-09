

CREATE PROCEDURE [dbo].[USP_TA_Auto_WF1_SendInitialMarketingCampaignFollowupMails] 
--===========================================================    
--Author  : Abhishek Dhoriya    
--Updated On : 02/27/2025   
--Description : Get All Initial Job Notification Followup Mails    
--Parameters : Exec [USP_TA_Auto_WF1_SendInitialMarketingCampaignFollowupMails] 1, NULL   
--===========================================================    
/*----------------------------------------------------------------------------------------------------  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo.      UpdatedDate              UpdatedBy                   Description  
1.         02-27-2025               Abhishek                    Created the Procedure For Sending Initial Marketing Campaign FollowupMails  
/*
2.         11-Aug-2025               Haresh Kyada
Steps 5–7: Insert into #FinalDataTable for different candidate follow-up scenarios.

Step 5: Non-engaged candidates where marketing email was not sent, 
        the email was unread, and the requirement status is 
        Open, Pipelined, or Open/Slot Over.

Step 6: Non-engaged candidates with activity-based follow-up, 
        marketing email sent but unread, and the requirement status is 
        Open, Pipelined, or Open/Slot Over.

Step 7: Closed or final follow-up to candidates where marketing, 
        non-engaged, and activity-based emails were sent and read, 
        and the requirement status is NOT Open, Pipelined, or Open/Slot Over.
*/

----------------------------------------------------------------------------------------------------  
*/ 
@ActualOrTrialRun INT = 1 -- Put 0 For  ActualRun and 1 for TrialRun
,@JobPortalLinkURL NVARCHAR(MAX) = NULL
AS
	BEGIN
		BEGIN TRY

			DECLARE @CanidateBaseURL NVARCHAR(MAX)
			DECLARE @JobLinkBaseURL NVARCHAR(MAX)
			DECLARE @FromEmailID     INT,
					@EmailTo         NVARCHAR(MAX),
					@EmailSubject    NVARCHAR(MAX),
					@EmailBody       NVARCHAR(MAX),
					@EmailSentTypeID INT,
					@CandidateID     INT,
					@RequirementID   INT,
					@UserID          INT,
					@CompanyID       INT,
					@UserTypeID      TINYINT,
					@IsSecureEmail   BIT=0

			DECLARE @DurationBetweenFollowUPInMinutes INT,
					@MaxFollowUpLimitCount            INT,
					@NonEngagerFollowUpID             INT,
					@ActivityBasedFollowUpID          INT,
					@DeactivatedRequirementFollowUpID INT,
					@MarektingMailTypeID              INT,
					@TenantMasterID                   INT

			DECLARE @NonEngagerFollowUpTitle1             AS NVARCHAR(MAX),
					@ActivityBasedFollowUpTitle2          AS NVARCHAR(MAX),
					@DeactivatedRequirementFollowUpTitle3 AS NVARCHAR(MAX)
			
			DECLARE @SiteUrl VARCHAR(100)
			
			SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='TalentArbor.SiteUrl' AND CompanyID=1

			IF ( @JobPortalLinkURL IS NULL )
				BEGIN
					SET @JobPortalLinkURL = @SiteUrl;
					--https://talentarbor.com/JobSeeker/JobDetails?rid=126401&tid=3&cid=262
					--https://talentarbor.com/JobSeeker/SearchJob
					--https://talentarbor.com/auth/jobseekerlogin
				END
		
				SET @NonEngagerFollowUpTitle1 = '/Views/MailTemplate/PowerAutomateWF1.cshtml'
				SET @ActivityBasedFollowUpTitle2 = '/Views/MailTemplate/PowerAutomateWF2.cshtml'
				SET @DeactivatedRequirementFollowUpTitle3 = '/Views/MailTemplate/PowerAutomateWF3.cshtml'
				SET @DurationBetweenFollowUPInMinutes = 4320--
				SET @MaxFollowUpLimitCount = 4

				--SELECT * from ViewMaster where viewpath=@NonEngagerFollowUpTitle1
				--SELECT * from ViewMaster where viewpath=@ActivityBasedFollowUpTitle2
				--SELECT * from ViewMaster where viewpath=@DeactivatedRequirementFollowUpTitle3
				
				SET @NonEngagerFollowUpID = 25 --Non Engager Follow Up
				SET @ActivityBasedFollowUpID = 26 --Activity Based Follow Up
				SET @DeactivatedRequirementFollowUpID = 27--Recurring Follow Up

				SET @MarektingMailTypeID = 2
				SET @TenantMasterID = 13
				SET @JobLinkBaseURL = Concat(@JobPortalLinkURL, 'JobSeeker/JobDetails?rid=#RequirementID#&tid=#TalentChannelID#&cid=#ClientID#');
				SET @CanidateBaseURL = Concat(@JobPortalLinkURL, 'auth/jobseekerlogin/');

				--IF( @ActualOrTrialRun = 1 )
				--	BEGIN
				--		SET @DurationBetweenFollowUPInMinutes = 1
				--	END

				--create table for final output data
				CREATE TABLE #FinalDataTable
					(
						 FromEmailID      INT
						 ,EmailTo         NVARCHAR(MAX)
						 ,EmailSubject    NVARCHAR(MAX)
						 ,EmailBody       NVARCHAR(MAX)
						 ,EmailSentTypeID INT
						 ,CandidateID     INT
						 ,RequirementID   INT
						 ,CompanyID       INT
						 ,UserID          INT
						 ,UserTypeID      TINYINT
						 ,IsSecureEmail   BIT
						 ,ClientID INT
						 ,TalentChannelID INT
					)

				-- Retrieve initial records from EmailToCandidate based on the latest flow or marketing email sent to the candidate
				
				--Setp 1) Step 1: Create temp table

				CREATE TABLE #LatestEligibleEmails (
					CandidateID INT,
					RequirementID INT,
					LatestTxnID INT,
					FollowUpCount INT
				);
				-- Step 2) Insert data into #LatestEligibleEmails table who is eligible for follow up email of non-engaged,partial engaed and activity based
				INSERT INTO #LatestEligibleEmails (CandidateID, RequirementID, LatestTxnID, FollowUpCount)
				SELECT 
					ETCTXNN.CandidateID,
					ETCC.RequirementID,
					MAX(ETCTXNN.EmailToCandidateTxnID) AS LatestTxnID,
					COUNT(*) AS FollowUpCount
				FROM EmailToCandidateTxn ETCTXNN
				JOIN EmailToCandidate ETCC 
					ON ETCTXNN.EmailToCandidateID = ETCC.EmailToCandidateID
				WHERE ETCC.EmailSentTypeID IN (
						@MarektingMailTypeID, 
						@NonEngagerFollowUpID,
						@ActivityBasedFollowUpID, 
						@DeactivatedRequirementFollowUpID
					)
				  AND ETCTXNN.CandidateID IS NOT NULL
				  AND ETCC.RequirementID IS NOT NULL
				  -- Exclude those who replied
				  AND NOT EXISTS (
						SELECT 1
						FROM EmailReceiveFromSvcCandidate ERSC
						JOIN EmailSendReceiveTxn ESRT 
							ON ERSC.EmailReceiveFromSvcID = ESRT.EmailReceiveFromSvcID
						WHERE ESRT.EmailToCandidateTxnID = ETCTXNN.EmailToCandidateTxnID
						  AND ERSC.CandidateID = ETCTXNN.CandidateID
				  )
				  -- Exclude selected candidates
				  AND NOT EXISTS (
						SELECT 1
						FROM Selection S
						JOIN SingleSelection SS 
							ON S.SelectionID = SS.SelectionID
						WHERE SS.ActionID >= 3
						  AND S.CandidateID = ETCTXNN.CandidateID
						  AND S.RequirementID = ETCC.RequirementID
				  )
				  AND DATEDIFF(MINUTE, ETCC.EmailSentDate, GETDATE()) < @DurationBetweenFollowUPInMinutes
				  AND ETCC.EmailSentDate >= CAST(CAST(
						CASE 
							WHEN DATENAME(WEEKDAY, GETDATE()) = 'Monday' 
								THEN GETDATE() - 3 -- Friday
							ELSE GETDATE() - 1 -- Previous day
						END AS DATE) AS DATETIME)
				  AND ETCC.EmailSentDate < DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0)
				GROUP BY ETCTXNN.CandidateID, ETCC.RequirementID
				HAVING COUNT(*) < @MaxFollowUpLimitCount;
				
				--Step-3) Create temp table to store latest email-to-candidate info
				CREATE TABLE #LatestEmailToCandidate (
					EmailToCandidateID INT,
					EmailToCandidateTxnID INT,
					FromEmailID VARCHAR(255),
					EmailTo VARCHAR(255),
					RequirementID INT,
					EmailSentDate DATETIME,
					EmailSentTypeID INT,
					DurationFromLastSentDateInMinutes INT,
					CandidateID INT,
					CandidateFirstName VARCHAR(255),
					EmailReadDate DATETIME NULL,
					EmailToCandidateReadFlagID INT NULL,
					JobtitleText VARCHAR(255),
					JobLocation VARCHAR(500) NULL,
					UserID INT,
					UserName VARCHAR(255),
					UserEmail VARCHAR(255),
					RequirementStatusID INT,
					StatusName VARCHAR(255),
					StatusDescription VARCHAR(MAX),
					ClientID INT,
					TalentChannelID INT NULL,
					CompanyID INT
				);
				--Step 4) Insert data into the #LatestEmailToCandidate table
				INSERT INTO #LatestEmailToCandidate
				(
					EmailToCandidateID,
					EmailToCandidateTxnID,
					FromEmailID,
					EmailTo,
					RequirementID,
					EmailSentDate,
					EmailSentTypeID,
					DurationFromLastSentDateInMinutes,
					CandidateID,
					CandidateFirstName,
					EmailReadDate,
					EmailToCandidateReadFlagID,
					JobtitleText,
					JobLocation,
					UserID,
					UserName,
					UserEmail,
					RequirementStatusID,
					StatusName,
					StatusDescription,
					ClientID,
					TalentChannelID,
					CompanyID
				)
				SELECT 
					ETC.EmailToCandidateID,
					ETCTXN.EmailToCandidateTxnID,
					ETC.FromEmailID,
					CM.Email AS EmailTo,
					ETC.RequirementID,
					ETC.EmailSentDate,
					ETC.EmailSentTypeID,
					DATEDIFF(MINUTE, ETC.EmailSentDate, GETDATE()) AS DurationFromLastSentDateInMinutes,
					ETCTXN.CandidateID,
					CM.FirstName as CandidateFirstName,
					ETCRF.EmailReadDate,
					ETCRF.EmailToCandidateReadFlagID,
					JTM.JobtitleText,
					ISNULL(CONCAT(RL.City, ',', RL.StateShortName, ' ', RL.ZipCode), NULL) AS JobLocation,
					UM.UserID,
					UM.DisplayUserName as UserName,
					UM.UserEmail,
					SM.StatusID AS RequirementStatusID,
					SM.StatusName,
					SM.StatusDescription,
					RM.ClientID,
					LNK.TalentChannelID,
					RM.CompanyID
				FROM EmailToCandidateTxn ETCTXN
				JOIN EmailToCandidate ETC ON ETCTXN.EmailToCandidateID = ETC.EmailToCandidateID
				JOIN #LatestEligibleEmails SUBQRY ON SUBQRY.LatestTxnID = ETCTXN.EmailToCandidateTxnID
				JOIN CandidateMaster CM ON ETCTXN.CandidateID = CM.CandidateID
				LEFT JOIN (
					SELECT 
						EmailToCandidateTxnID, 
						MAX(EmailToCandidateReadFlagID) AS MaxReadFlagID
					FROM EmailToCandidateReadFlag WITH(NOLOCK)
					GROUP BY EmailToCandidateTxnID
				) reads ON reads.EmailToCandidateTxnID = ETCTXN.EmailToCandidateTxnID

				LEFT JOIN EmailToCandidateReadFlag ETCRF ON ETCRF.EmailToCandidateReadFlagID = reads.MaxReadFlagID 
				JOIN RequirementMaster RM ON ETC.RequirementID = RM.RequirementID
				JOIN RequirementStatusTxn RSTXN ON RSTXN.RequirementID = RM.RequirementID
				JOIN StatusMaster SM ON RSTXN.StatusID = SM.StatusID
				LEFT JOIN LinkedServerMaster LNK ON LNK.CompanyID = RM.CompanyID
				LEFT JOIN JobTitleMaster JTM ON RM.JobTitleID = JTM.JobTitleID
				LEFT JOIN vw_RequirementLocation RL ON ETC.RequirementID = RL.RequirementID
				JOIN UserMaster UM ON UM.UserID = ETC.UserID
				WHERE UM.IsActive = 1
				  AND RSTXN.StatusID IN (1, 6, 10, 11, 13) -- Active requirements
  
								AND NOT EXISTS (
						SELECT 1
						FROM Beta_vw_FlagCandidateList FL
						WHERE FL.CandidateID = ETCTXN.CandidateID
				  )
				
				-- Step 5) Insert into #FinalDataTable: non-engaged candidates with no marketing email sent, email unread, and requirement status in (Open, Pipelined, Open/Slot Over)

				INSERT INTO #FinalDataTable
						(FromEmailID
						 ,EmailTo
						 ,EmailSubject
						 ,EmailBody
						 ,EmailSentTypeID
						 ,CandidateID
						 ,RequirementID
						 ,UserID
						 ,CompanyID
						 ,UserTypeID
						 ,IsSecureEmail
						 ,ClientID
						 ,TalentChannelID)
				SELECT --Top 1
					FRDT.FromEmailID AS EmailFromID
					,Lower(FRDT.EmailTo) AS EmailTo
					,VM.ViewName AS Subject
					,REPLACE(
					REPLACE(
					REPLACE(
						REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									REPLACE(
										REPLACE(
											REPLACE(
												VM.ViewContent, 
												'#CandidateFirstName#', ISNULL(FRDT.CandidateFirstName,'Job Seeker')
												), 
										'#JobTitle#', ISNULL(FRDT.JobtitleText,'')
										), 
									'#Location#',ISNULL(FRDT.JobLocation,'')
									), 
								'#UserName#', ISNULL(FRDT.UserName, '')
								), 
							'#UserEmail#', ISNULL(FRDT.UserEmail, '')
							),
						'#JobLink#', @JobLinkBaseURL
						),
					'#CandidateProfileLink#', @CanidateBaseURL
					),
					'#RequirementID#', LTRIM(RTRIM(STR(FRDT.RequirementID)))
					),
					'#ClientID#', LTRIM(RTRIM(STR(FRDT.ClientID)))
					),
					'#TalentChannelID#', LTRIM(RTRIM(STR(FRDT.TalentChannelID)))
					)
					AS EmailBody
					,@NonEngagerFollowUpID AS EmailSentTypeID
					,FRDT.CandidateID
					,FRDT.RequirementID
					,FRDT.UserID
					,FRDT.CompanyID 
					,1 AS UserTypeID
					,0 AS IsSecureEmail
					,FRDT.ClientID
					,TalentChannelID
				FROM   #LatestEmailToCandidate FRDT --WITH (NOLOCK)
				INNER JOIN ViewMaster VM WITH(NOLOCK) ON VM.ViewPath=@NonEngagerFollowUpTitle1
				WHERE  VM.ViewPath = @NonEngagerFollowUpTitle1
				AND FRDT.EmailSentTypeID IN ( @MarektingMailTypeID)
				AND FRDT.RequirementStatusID IN ( 1, 6, 10, 11,13 )
				AND FRDT.EmailReadDate IS NULL

				-- Step 6) Insert into #FinalDataTable: non-engaged candidates with activity-based(partial engaged) follow-up, marketing email sent but unread, and requirement status in (Open, Pipelined, Open/Slot Over)

				INSERT INTO #FinalDataTable
					(FromEmailID
					 ,EmailTo
					 ,EmailSubject
					 ,EmailBody
					 ,EmailSentTypeID
					 ,CandidateID
					 ,RequirementID
					 ,UserID
					 ,CompanyID
					 ,UserTypeID
					 ,IsSecureEmail
					 ,ClientID)
				SELECT 
					FRDT.FromEmailID AS EmailFromID
					,Lower(FRDT.EmailTo) AS EmailTo
					,VM.ViewName AS Subject
					,REPLACE(
					REPLACE(
					REPLACE(
					REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									REPLACE(
										VM.ViewContent, 
										'#CandidateFirstName#', ISNULL(FRDT.CandidateFirstName,'Job Seeker')
									), 
									'#CandidateProfileLink#', @CanidateBaseURL
								), 
								'#JobPortalLink#', concat(@JobPortalLinkURL,'JobSeeker/SearchJob')
							), 
							'#UserName#', ISNULL(FRDT.UserName, '')
						), 
						'#UserEmail#', ISNULL(FRDT.UserEmail, '')
					),
					'#RequirementID#', LTRIM(RTRIM(STR(FRDT.RequirementID)))
					),
					'#ClientID#', LTRIM(RTRIM(STR(FRDT.ClientID)))
					),
					'#TalentChannelID#', LTRIM(RTRIM(STR(FRDT.TalentChannelID)))
					)AS EmailBody
					,@ActivityBasedFollowUpID AS EmailSentTypeID
					,FRDT.CandidateID
					,FRDT.RequirementID
					,FRDT.UserID
					,FRDT.CompanyID 
					,1 AS UserTypeID
					,0 AS IsSecureEmail
					,FRDT.ClientID
				FROM   #LatestEmailToCandidate FRDT --WITH (NOLOCK)
				INNER JOIN ViewMaster VM WITH(NOLOCK) 
					ON VM.ViewPath=@ActivityBasedFollowUpTitle2
				WHERE  VM.ViewPath = @ActivityBasedFollowUpTitle2
				   AND FRDT.EmailSentTypeID IN ( @MarektingMailTypeID, @NonEngagerFollowUpID)
				   AND FRDT.RequirementStatusID IN ( 1, 6, 10, 11 ,13)
				   AND FRDT.EmailReadDate IS NOT NULL
				   AND FRDT.EmailToCandidateReadFlagID IS NOT NULL

				-- Step 7) Insert into #FinalDataTable: final follow-up for candidates with sent & read marketing, non-engaged, and activity-based emails, and requirement status NOT IN (Open, Pipelined, Open/Slot Over)

				INSERT INTO #FinalDataTable
					(FromEmailID
					 ,EmailTo
					 ,EmailSubject
					 ,EmailBody
					 ,EmailSentTypeID
					 ,CandidateID
					 ,RequirementID
					 ,UserID
					 ,CompanyID
					 ,UserTypeID
					 ,IsSecureEmail
					 ,ClientID)
				SELECT --Top 1
					FRDT.FromEmailID AS EmailFromID
					,Lower(FRDT.EmailTo) AS EmailTo
					,VM.ViewName AS Subject
					,REPLACE(
						REPLACE(
						REPLACE(
						REPLACE(
						REPLACE(
							REPLACE(
								REPLACE(
									REPLACE(
										VM.ViewContent, 
										'#CandidateFirstName#', ISNULL(FRDT.CandidateFirstName, '')
									), 
									'#CandidateProfileLink#', @CanidateBaseURL
								), 
								'#JobPortalLink#', concat(@JobPortalLinkURL,'JobSeeker/SearchJob')
							), 
							'#UserName#', ISNULL(FRDT.UserName, '')
						), 
						'#UserEmail#', ISNULL(FRDT.UserEmail, '')
					),
					'#RequirementID#', LTRIM(RTRIM(STR(FRDT.RequirementID)))
					),
					'#ClientID#', LTRIM(RTRIM(STR(FRDT.ClientID)))
					),
					'#TalentChannelID#', LTRIM(RTRIM(STR(FRDT.TalentChannelID)))
					) AS EmailBody

					,@DeactivatedRequirementFollowUpID AS EmailSentTypeID
					,FRDT.CandidateID
					,FRDT.RequirementID
					,FRDT.UserID
					,FRDT.CompanyID
					,1 AS UserTypeID
					,0 AS IsSecureEmail
					,FRDT.ClientID
				FROM   #LatestEmailToCandidate FRDT
					   INNER JOIN ViewMaster VM WITH(NOLOCK) ON VM.ViewPath=@DeactivatedRequirementFollowUpTitle3
				WHERE  VM.ViewPath = @DeactivatedRequirementFollowUpTitle3
				   AND FRDT.EmailSentTypeID IN ( @MarektingMailTypeID, @NonEngagerFollowUpID,@ActivityBasedFollowUpID)
				   AND FRDT.RequirementStatusID NOT IN ( 1, 6, 10, 11,13 )		   
				   AND FRDT.EmailReadDate IS NOT NULL
				   AND FRDT.EmailToCandidateReadFlagID IS NOT NULL
		  
		
				-----------------------------------------
				---for check hoew many record
				--select * from #FinalDataTable
				----------------------------------------------------------------------------------------------------------
				DECLARE TempCursor CURSOR FOR
					SELECT  FromEmailID
						,EmailTo
						,EmailSubject
						,EmailBody
						,EmailSentTypeID
						,CandidateID
						,RequirementID
						,CompanyID
						,UserID
						,UserTypeID
						,IsSecureEmail
					FROM #FinalDataTable FDT WITH (NOLOCK)
			
				OPEN TempCursor;
				FETCH NEXT FROM TempCursor INTO @FromEmailID, @EmailTo, @EmailSubject, @EmailBody, @EmailSentTypeID,			@CandidateID, @RequirementID, @CompanyID, @UserID, @UserTypeID,
					@IsSecureEmail;

				 -- Loop through the rows
				WHILE @@FETCH_STATUS = 0
					BEGIN
						-- Execute the stored procedure for each row
						IF ( @EmailSubject IS NOT NULL AND @EmailBody IS NOT NULL )
							BEGIN
								EXEC USP_SC_IU_EmailToCandidate
								@FromEmailID,
								@EmailTo,
								@EmailSubject,
								@EmailBody,
								@EmailSentTypeID,
								@CandidateID,
								@RequirementID,
								@UserID,
								NULL,
								NULL,
								NULL,
								NULL,
								0,
								@CompanyID,
								@UserTypeID,
								@IsSecureEmail;
							END
							
						-- Fetch the next row
						FETCH NEXT FROM TempCursor INTO @FromEmailID, @EmailTo, @EmailSubject, @EmailBody,
						@EmailSentTypeID, @CandidateID, @RequirementID, @CompanyID, @UserID, @UserTypeID,
						@IsSecureEmail;
					END;

				-- Close and deallocate the cursor
				CLOSE TempCursor;

				DEALLOCATE TempCursor;
		 

			DROP TABLE #LatestEmailToCandidate;
			DROP TABLE #LatestEligibleEmails;
			DROP TABLE #FinalDataTable;
	END TRY
		BEGIN CATCH
			EXEC dbo.uspErrorHandling;
		END CATCH;
	END;

GO

