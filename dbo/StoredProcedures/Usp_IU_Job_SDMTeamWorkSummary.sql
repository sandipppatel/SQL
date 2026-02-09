 
 CREATE PROCEDURE [Usp_IU_Job_SDMTeamWorkSummary]
/*  
--=============================================
--	Author		: Sandip Patel
--	Created On	: 07/Sep/2021
--	Description	: Previous day statistics records saved to physical table 'SDMTeamWorkSummary'
     Parameters	: EXEC  [dbo].[Usp_IU_Job_DailyStatistics]
=============================================
*/
AS
BEGIN
         BEGIN TRY
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
             SET NOCOUNT ON;

			DECLARE 
			@Active    BIT      = 0,
			@UserID    INT      =  0,
			@CompanyID TINYINT  = 1,
			@LogInUserID INT=0
			
			DECLARE @Inhouse INT =0
			DECLARE @InHouseClientID INT=110
		
			SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
				inner join UserPermission UM WITH(NOLOCK)
					ON UM.PermissionID=P.PermissionID 
			WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID
			            
             --IF @StartDate IS NULL
             --    BEGIN
             --        SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 365, GETDATE()));
             --    END;
             --IF @EndDate IS NULL
             --    BEGIN
             --        SET @EndDate = GETDATE();
             --    END;
   --         SET @StartDate = dateadd(d, datediff(d, 0, @StartDate), 0)			
			
			--SET @EndDate=DATEADD(ms, 86399997,convert(varchar(12), @EndDate ,101))

			--IF OBJECT_ID('tempdb..#GPMTable') IS NOT NULL
			--	BEGIN
			--		DROP TABLE #GPMTable
			--	END
		 --  IF OBJECT_ID('tempdb..#GPTable') IS NOT NULL
			--BEGIN
			--	DROP TABLE #GPTable
			--END

			IF OBJECT_ID('tempdb..#SDMTable') IS NOT NULL
			BEGIN
				DROP TABLE #SDMTable
			END
			CREATE TABLE #SDMTable(UsrID INT NOT NULL, ID INT IDENTITY(1,1) NOT NULL)

			INSERT INTO #SDMTable(UsrID)
			SELECT DISTINCT UM.UserID
			FROM UserMaster UM WITH (NOLOCK) 
				INNER JOIN UserCompanyTxn uct WITH (NOLOCK) 
					ON um.UserID=uct.UserID 			
				INNER JOIN RoleMaster RM WITH (NOLOCK) 
					ON RM.RoleID=UM.RoleID
			WHERE uct.CompanyID= @CompanyID
				AND UM.RoleID IN(6,11,12,28,30)--Operation Manager,Service Delivery Manager,Sr. Service Delivery Manager,Associate Service Delivery Manager,Director Service Delivery
				AND um.IsActive=1
				AND uct.IsActive=1
			

			DECLARE @SMin INT  = 1, @Smax INT = (Select MAX(ID) from #SDMTable)

			While @SMin <= @Smax
			BEGIN

				SELECT @UserID = UsrID from #SDMTable where ID = @SMin


				DECLARE @tblUser TABLE
				(UserID int, 
				ParentUserID int
				)
			
				;WITH Selects AS (
						 SELECT d.userID,isnull(@UserID,ParentUserID) as ParentUserID
						FROM    UserReportAuthority d
						WHERE   d.UserID = isnull(@UserID,d.userID) 
						UNION ALL
						SELECT  t.UserID, CASE when t.ParentUserID <> @userID THEN @userID ELSE  isnull(@UserID,t.ParentUserID) END
						FROM    UserReportAuthority t INNER JOIN
								Selects s ON t.ParentUserID = s.userID and 
								((@UserID IS  NULL AND t.CompanyID=0) OR (@UserID IS NOT NULL AND t.CompanyID=1))
				)
				INSERT INTO @tblUser(UserID,ParentUserID)
				SELECT  UserID,ISNULL(ParentUserID,UserID)
				FROM    Selects
 
			 
			 DECLARE @DaysDiff INT= 0, @min INT = 0,    
					@StartDate DATETIME = NULL, 
					@EndDate   DATETIME = NULL;

			 SET @StartDate  = CAST(DATEADD(day,-1,Getdate()) as date)
			 SET @EndDate  = @StartDate + '23:59:59.000'

             --SET @NumberOfDays = dbo.UDF_GetWorkDaysRemoveWeekend(@StartDate, @EndDate);
             SET @DaysDiff = DATEDIFF(DAY, @StartDate, @EndDate);

             Select  @UserID as SDMID

			 WHILE @min  <   (@DaysDiff + 1)
				BEGIN
					SET @StartDate  = @StartDate
					SET @EndDate  = @StartDate + '23:59:59.000'

					Select @StartDate, @EndDate, @UserID


					;WITH SSA (UserID  ,DisplayUserName ,Submission ,Shortlisted ,Interview ,Hired ,Calls ,VoiceCalls ,Emails ,
							RequirementAssign ,TeamLead ,UserRole ,SDMUserID ,SDM ,StartDate) as (
					SELECT um.UserID, um.DisplayUserName, submission.Counts, Shortlisted.Counts, Interview.Counts, Placement.Counts, Calls.Counts, VoiceCalls.Counts, Emails.Counts,
							ReqAssign.Counts, ParentreportingUser.DisplayUserName,userRoles.RoleName,@UserID, 
							(Select  UMT.DisplayUserName from  Usermaster UMT WITH (NOLOCK) 
									Where UMT.UserID = @UserID 
								) as SDM, @StartDate as StartDate
 					FROM UserMaster UM WITH (NOLOCK)  
			 
					--submisison
						 LEFT JOIN(
							SELECT COUNT(MS.SelectionID) AS Counts,
								MSAction.UserID
							FROM MultipleSelection MS WITH (NOLOCK)
							INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
							INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
							INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
							INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3
								AND MSAction.SelectionID = Ms.SelectionID
                 			INNER JOIN RequirementMaster RM WITH(NOLOCK)
								ON rm.RequirementID=SS.RequirementID
							WHERE ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND  Ms.CompanyID = @CompanyID
							   AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
							   AND SM.SubmissionStatus = 2
							   AND SS.CandidateID NOT IN
							 (
								 SELECT CandidateID
								 FROM CandidatePortal WITH (NOLOCK)
								 WHERE PortalNameID = 18
							 )
							 GROUP BY MSAction.UserID
						)submission ON submission.UserID = um.UserID --shortlisted
						LEFT JOIN(
						 SELECT COUNT(MS.SelectionID) AS Counts,
								MSAction.UserID
						 FROM MultipleSelection MS WITH (NOLOCK)
							  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
							  INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3
																					 AND MSAction.SelectionID = Ms.SelectionID
								INNER JOIN RequirementMaster RM WITH(NOLOCK)
									ON rm.RequirementID=SS.RequirementID

						 WHERE 
						 ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND Ms.CompanyID = @CompanyID
							   AND Ms.ActionTaken = 4
							   AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
							   AND SS.CandidateID NOT IN
						 (
							 SELECT CandidateID
							 FROM CandidatePortal WITH (NOLOCK)
							 WHERE PortalNameID = 18
						 )
						 GROUP BY MSAction.UserID
					 ) Shortlisted ON Shortlisted.UserID = um.UserID ----Interview
			 
					 LEFT JOIN(                 
						 SELECT COUNT(MS.SelectionID) AS Counts,
								MSAction.UserID
						 FROM MultipleSelection MS WITH (NOLOCK)
							  INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
							  INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
							  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
							  INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3
																					 AND MSAction.SelectionID = Ms.SelectionID
							  INNER JOIN
						 (
							 SELECT ID.InterviewDetailID,
									ID.InterviewID,
									ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID ASC) srno,
									InterviewDateTime
							 FROM InterviewDetail ID WITH (NOLOCK)
						 ) IDtl ON IDtl.InterviewID = IM.InterviewID
								   AND IDtl.srno = 1
                 			INNER JOIN RequirementMaster RM WITH(NOLOCK)
									ON rm.RequirementID=SS.RequirementID

						 WHERE 
						 ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND  Ms.CompanyID = @CompanyID
							   AND IDtl.InterviewDateTime BETWEEN @StartDate AND @EndDate
							   AND Ms.ActionTaken = 5
							   AND SS.CandidateID NOT IN
						 (
							 SELECT CandidateID
							 FROM CandidatePortal WITH (NOLOCK)
							 WHERE PortalNameID = 18
						 )
						 GROUP BY MSAction.UserID
					 ) Interview ON Interview.UserID = um.UserID ----Placement
					 LEFT JOIN(
						 SELECT COUNT(S.SelectionID) AS Counts,
								MSAction.UserID
						 FROM dbo.Selection AS S WITH (NOLOCK)
							  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
							  INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3
																					 AND MSAction.SelectionID = Ms.SelectionID
							  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
							  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
							  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
							  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
							  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                 			INNER JOIN RequirementMaster RM WITH(NOLOCK)
									ON rm.RequirementID=S.RequirementID

						 WHERE 
						 ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND  Ms.CompanyID = @CompanyID
							   AND SS.ActionID = 7
							   AND Ms.ActionTaken = 7
							   AND OAM.HiringStatusID = 2
							   AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
							   AND S.CandidateID NOT IN
						 (
							 SELECT CandidateID
							 FROM CandidatePortal WITH (NOLOCK)
							 WHERE PortalNameID = 18
						 )
						 GROUP BY MSAction.UserID
					 ) Placement ON Placement.UserID = um.UserID ----submission comment 
						--  LEFT JOIN
					 --(
						-- SELECT COUNT(1) Counts,
						--		IDs.UserID
						-- FROM IntensityDetailSelection IDS WITH (NOLOCK)
						-- WHERE IDS.CompanyID = @CompanyID
						--	   AND IDS.CommentDate BETWEEN @StartDate AND @EndDate
						-- GROUP BY IDs.UserID
					 --) Submissioncomment ON Submissioncomment.UserID = Um.UserID ----Calls
						  LEFT JOIN
					 (
						 SELECT COUNT(1) AS Counts,
								CCCT.UserID
						 FROM CallConversation CC WITH (NOLOCK)
							  INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID
                 			LEFT JOIN RequirementMaster RM WITH(NOLOCK)
									ON rm.RequirementID=CCCT.RequirementID

						 WHERE 
						 ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR ISNULL(RM.RequirementID,0)=0
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND  CC.CompanyID = @CompanyID
							   AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
							   AND  TemplateID NOT IN(12,19) --Otrher then Voice Message 
							   AND CCCT.CandidateID NOT IN
						 (
							 SELECT CandidateID
							 FROM CandidatePortal WITH (NOLOCK)
							 WHERE PortalNameID = 18
						 )
						 GROUP BY CCCT.UserID
					 ) Calls ON Calls.UserID = Um.UserID -- VoiceCalls
					 LEFT JOIN
					 (
						 SELECT COUNT(1) AS Counts,
								CCCT.UserID
						 FROM CallConversation CC WITH (NOLOCK)
							  INNER JOIN CandidateCallConversationTxn CCCT WITH (NOLOCK) ON CCCT.CallConversationID = CC.CallConversationID
						 LEFT JOIN RequirementMaster RM WITH(NOLOCK)
									ON rm.RequirementID=CCCT.RequirementID

						 WHERE 
						 ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR ISNULL(RM.RequirementID,0)=0
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND   CC.CompanyID = @CompanyID
							   AND CandidateCallConversationDate BETWEEN @StartDate AND @EndDate
							   AND TemplateID IN(12,19) --Voice Message 
							   AND CCCT.CandidateID NOT IN
						 (
							 SELECT CandidateID
							 FROM CandidatePortal WITH (NOLOCK)
							 WHERE PortalNameID = 18
						 )
						 GROUP BY CCCT.UserID
					 ) VoiceCalls ON VoiceCalls.UserID = Um.UserID --Email

					 LEFT JOIN
					 (
						 SELECT COUNT(1) AS Counts,
								ETC.UserID
						 FROM EmailToCandidate etc WITH (NOLOCK)
							  INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
						 LEFT JOIN RequirementMaster RM WITH(NOLOCK)
									ON rm.RequirementID=etc.RequirementID

						 WHERE 
						 ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
										(RM.ClientID<>@InHouseClientID
										OR ISNULL(RM.RequirementID,0)=0
										OR (RM.RequirementID IN (
										(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
												union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
										))))
							AND   etc.CompanyID = @CompanyID
							   AND etc.RequirementID IS NOT NULL
							   AND ETC.EmailSentDate BETWEEN @StartDate AND @EndDate
						 GROUP BY ETC.UserID
					 ) Emails ON Emails.UserID = UM.UserID --Actual Requirement Assign
						  LEFT JOIN
					 (
						 SELECT COUNT(1) AS Counts,
								RAT.UserID
						 FROM RequirementAssignTxn RAT WITH (NOLOCK)
						 WHERE RAT.CompanyID = @CompanyID
							   AND rat.IsRequirementAssignedActive = 1
							   AND RAT.RequirementAssignDate BETWEEN @StartDate AND @EndDate
						 GROUP BY RAT.UserID
					 ) ReqAssign ON ReqAssign.UserID = UM.UserID --Assign Requirement
    
						  LEFT JOIN
					 (
						 SELECT MIN(UserActiveFromDate) UserActiveFromDate,
								UAF.UserID
						 FROM UserActiveFrom UAF WITH (NOLOCK)
						 GROUP BY UAF.UserID
					 ) UserActiveFrom ON UserActiveFrom.UserID = UM.UserID
						  INNER JOIN LocationMaster LM WITH (NOLOCK) ON LM.LocationID = UM.LocationID
						  INNER JOIN
					 (
						 SELECT userID,
								uct.CompanyID
						 FROM UserCompanyTxn uct WITH (NOLOCK)
						 WHERE CompanyID = @CompanyID
						 GROUP BY userID,
								  CompanyID
					 ) uct ON uct.UserID = um.UserID
					LEFT JOIN @tblUser URA ON URA.UserID = UM.UserID
					LEFT JOIN UserMaster TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
					LEFT JOIN UserReportAuthority reportingUser WITH (NOLOCK) ON reportingUser.UserID = UM.UserID
					LEFT JOIN UserMaster ParentreportingUser WITH (NOLOCK) ON ParentreportingUser.UserID = reportingUser.ParentUserID
					LEFT JOIN RoleMAster userRoles WITH(NOLOCK) ON userRoles.RoleID=UM.RoleID
					LEFT JOIN RoleMAster parentRoles WITH(NOLOCK) ON parentRoles.RoleID=ParentreportingUser.RoleID
					--LEFT JOIN #GPTable GP ON GP.UserID=um.UserID
					 WHERE((@Active = 1
							AND UM.IsActive = 1)
						   OR (@Active = 0
							   AND 1 = 1))
						  AND UM.RoleID IN(8, 35, 36, 13, 14, 28,12)
					 AND ((@UserID <> 0
						   AND (UM.UserID = @UserID
								OR TLUM.UserID = @UserID))
						  OR (@UserID = 0
							  AND 1 = 1))
						AND NOT EXISTS(  Select 1 from [dbo].[SDMTeamWorkSummary] S
							WITH(NOLOCK) Where CAST(s.Startdate as date)  = CAST(@StartDate as DATE)
								  and  s.SDMUserId = @UserID and URA.UserID = s.UserID)
						 
					  )
					 INSERT INTO SDMTeamWorkSummary
						( UserID  ,DisplayUserName ,Submission ,Shortlisted ,Interview ,Hired ,Calls ,VoiceCalls ,Emails ,
							RequirementAssign ,TeamLead ,UserRole ,SDMUserID ,SDM ,StartDate )
					Select UserID  ,DisplayUserName ,Submission ,Shortlisted ,Interview ,Hired ,Calls ,VoiceCalls ,Emails ,
							RequirementAssign ,TeamLead ,UserRole ,SDMUserID ,SDM ,StartDate from SSA
					WHERE (ISNULL(Submission,0)	+ ISNULL(Shortlisted,0)	+ ISNULL(Interview,0)	+ ISNULL(Hired,0)	+ ISNULL(Calls,0)	+ ISNULL(VoiceCalls,0)	+ ISNULL(Emails,0)	+ ISNULL(RequirementAssign,0)) > 0
             
					SET  @StartDate = DATEADD(dd,1,@StartDate); 
					SET @min = @min + 1;
			
				END

			SET @UserID = 0;
			SET @SMin = @SMin + 1;
			END 	
		   --DROP Table #GPMTable
		   --DROP Table #GPTable

		    
             --================================================
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

