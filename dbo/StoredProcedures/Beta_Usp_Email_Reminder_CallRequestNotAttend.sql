

CREATE PROCEDURE  [Beta_Usp_Email_Reminder_CallRequestNotAttend]
/*
Author       :	SHAILESH DESAI
Created On   :	18/SEPT/2020
Description  :	send email to AM TL for Recruiter not taking any action on Candidate Call Schedule Request
Parameters   :  Exec [Beta_Usp_Email_Reminder_CallRequestNotAttend]
========================================================================
Changed History -------------------------
========================================================================
No	Date		UpdatedBy		Desc
1	12Mar2021	Sandip Patel.	Remove commente Temp Table when it created.
*/    
AS
BEGIN
       BEGIN TRY
             SET NOCOUNT ON             
			 IF OBJECT_ID('tempdb..#tblCandidate')IS NOT NULL
				BEGIN
						DROP TABLE #tblCandidate
				END

			 DECLARE @minCan INT
             DECLARE @maxCan INT
             DECLARE @CandidateID INT=0
             Declare @Emailto varchar(255) = null
			 Declare @FirstName varchar(255) = null
			 DECLARE @EmailSubjects varchar(255) = null	


			  DECLARE @FromEmailID VARCHAR(1000)= '';
			  DECLARE @UserID INT= 0;
	    
			SELECT @FromEmailID = FM.FromEmailID,                    
                    @UserID = UM.UserID
             FROM UserMaster UM WITH (NOLOCK)
                  INNER JOIN UserCompanyTxn uTxn WITH (NOLOCK) 
					ON uTxn.UserID = UM.UserID AND UTxn.ClientAccountTypeID = 1
				  INNER JOIN FromEmailMaster FM WITH (NOLOCK) ON FM.FromEmailID=uTxn.FromEmailID
					AND FM.IsActive = 1
                  AND FM.ClientAccountTypeID = 1
             WHERE um.UserID = 55
				AND UM.CompanyID = 1;

				SELECT CM.Email
                    ,CM.CandidateID
					,CM.FirstName
					,RM.RequirementCode
					,RM.RequirementID
					,ACname.UserEmail AS AMEmail
					,TeamLead.UserEmail AS TLEMail					
                    ,ROW_NUMBER() over (order by cm.candidateID) as rowid 
				INTO #tblCandidate
				FROM EventsCalendar EC WITH(NOLOCK)
				Inner Join EventsInvitation EI WITH(NOLOCK) ON EI.EventsCalendarID = EC.EventsCalendarID
				Inner Join EventsFollowUp EF WITH(NOLOCK) ON EF.EventsCalendarID = EC.EventsCalendarID
				Inner Join Selection SS WITH(NOLOCK) ON SS.SelectionID = EF.SelectionID
				Inner Join CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = SS.CandidateID
				Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = SS.RequirementID
				LEFT OUTER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID
				LEFT OUTER JOIN UserMaster ACname WITH (NOLOCK) ON ACname.UserID = RUT.AccountManager
				LEFT OUTER JOIN UserMaster TeamLead WITH (NOLOCK) ON RUT.TeamLead = TeamLead.UserID				
				WHERE EF.FollowUpTypeID = 10
				--AND CONVERT(VARCHAR,DATEADD(HOUR, 1, CAST(StartDate as DATETIME) + CAST(StartTime as DATETIME)), 20)  = CONVERT(VARCHAR, CAST(GETDATE() AS DATETIME), 20)
				AND ((isdate(convert(varchar(10) ,StartDate)) =1 AND dateadd(minute,15, CONCAT(convert(varchar(10) ,StartDate) ,' ', convert(varchar(12), StartTime)) )
				 between dateadd(minute,-15,getdate())
				AND dateadd(minute,15,getdate()))
				 OR  (isdate(convert(varchar(10) ,StartDate)) = 0 and 1 = 2 ))
				AND NOT EXISTS(Select 1 FROM EventsInvitation EI WITH(NOLOCK) WHERE EI.EventsCalendarID = EC.EventsCalendarID AND ISCallDone = 1)
				--SELECT * FROM #tblCandidate


			SELECT @minCan = 1, @maxCan = COUNT(rowid)
             FROM #tblCandidate
             WHILE (@maxCan >= @minCan)
                           BEGIN								 
								 DECLARE @CandidateName VARCHAR(200)= '';
								 DECLARE @ClientName VARCHAR(200)= '';
								 DECLARE @ClientID INT= 0;
								 DECLARE @RequirementCode VARCHAR(200)= '';
								 DECLARE @RequirementID INT= 0;
								 DECLARE @EmailBody VARCHAR(MAX)= '';
                     
								 DECLARE @EmailCC VARCHAR(1000)= '';
								 DECLARE @EmailBCC VARCHAR(1000)= '';
								 DECLARE @EmailSubject VARCHAR(1000)= '';
								 SET @EmailBody =
								 (
									 SELECT ViewContent
									 FROM ViewMaster WITH (NOLOCK)
									 WHERE ViewPath = '/Views/MailTemplate/InternalMailforCallScheduleRequestNotAttendByUser.cshtml'
										   AND CompanyID = 1
								 );

								 SELECT @CandidateID = CandidateID,
										@CandidateName = FirstName,
										@RequirementID = RequirementID,
										@RequirementCode = RequirementCode,                            
										@EmailSubject = 'Not Taking Any Action On Call Request',
										@EmailTo = AMEmail+';'+TLEmail										
								 FROM #tblCandidate
								 WHERE rowId = @maxCan;

								 DECLARE @EmailText VARCHAR(MAX)= NULL;

								 IF(@EmailBody <> '')
									 BEGIN
										 SET @EmailText = @EmailBody;
										 SET @EmailText = REPLACE(@EmailText, '#CandidateName#', ISNULL(@CandidateName, ''));
										 SET @EmailText = REPLACE(@EmailText, '#ReqCode#', ISNULL(@RequirementCode, ''));					    
									 END;

								 DECLARE @ID INT= 0;								 

								--SELECT   @EmailTo,
								--			   NULL,
								--			   @EmailCC,
								--			   @EmailSubject,
								--			   @EmailText,
								--			   @FromEmailID,
								--			   @UserID

								 EXEC Beta_usp_IU_EmailNotificationToUser
											   @EmailTo,
											   NULL,
											   @EmailCC,
											   @EmailSubject,
											   @EmailText,
											   @FromEmailID,
											   @UserID,
											   1,
											   @ID OUTPUT;
										  SELECT @ID;

									 SET @maxCan = @maxCan - 1 

						   END
             --====================================================			 
             
             SET NOCOUNT OFF
       END TRY
       BEGIN CATCH
             EXEC uspErrorHandling
       END CATCH;
END

GO

