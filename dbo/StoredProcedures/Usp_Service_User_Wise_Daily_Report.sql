
CREATE PROCEDURE [dbo].[Usp_Service_User_Wise_Daily_Report]
/*
Author		:	Haresh 
Created ON.	:	07/27/2021
Description :	Send the daily email to SDM,DDM group by requirement and user
Parameter	:	EXec [Usp_Service_User_Wise_Daily_Report] 
*/
AS
BEGIN
	BEGIN TRY
		
		SET NOCOUNT ON
		
		DECLARE @StartDate DATETIME = DATEADD(d,DATEDIFF(d,0,getdate()),0),
			@EndDate   DATETIME = DATEADD(ms, -2,  CAST(CONVERT(date, DATEADD (DAY,1,getdate())) AS varchar(10))),
			@CompanyID TINYINT	= 1

		DECLARE @InHouseClientID INT=110
		
		IF(OBJECT_ID('tempdb..#DailyReport') IS NOT NULL)
			BEGIN
				DROP TABLE #DailyReport;
			END;
			

        CREATE TABLE #DailyReport(RequirementID INT,UserID INT,Assessment INT,Prospective INT,ReadyToSubmit INT,Submission INT,Shortlisted INT,Interview INT,
			 OfferReceived INT,OfferAccepted INT,Hired INT,NotSubmitted INT,Rejected INT, Withdraw INT, Concluded INT );
             
			--Jr. Recruiter,Recruiter and Sr. Recruiter
			 INSERT INTO #DailyReport
			SELECT s.RequirementID,
				um.UserID,
				SUM(CASE WHEN Ms.ActionTaken = 1 THEN 
						1 
					ELSE 0
					END) AS Assessment,
				SUM(CASE WHEN Ms.ActionTaken = 2 THEN 
					1
					ELSE 0
					END) AS Prospective,
				SUM(CASE WHEN SS.ActionID = 3 AND SM.SubmissionStatus = 1 THEN 
					1
					ELSE 0
					END) AS ReadyToSubmit,
				SUM(CASE WHEN Ms.ActionTaken = 3 AND SS.ActionID >= 3 AND SM.SubmissionStatus = 2 THEN 
					1
					ELSE 0
					END) AS Submission,
				SUM(CASE WHEN MShort.ActionTaken = 4 AND SS.ActionID=4 THEN 
					1
					ELSE 0
					END) AS Shortlisted,
				SUM(CASE WHEN SS.ActionID >= 5 AND MS.ActionTaken = 5 AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate THEN 
					1
					ELSE 0
					END) AS Interview,
				SUM(CASE WHEN MS.ActionTaken = 6 THEN 
					1
					ELSE 0
					END) AS [OfferReceived],
				SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 1 AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate THEN 
					1
					ELSE 0
					END) AS [OfferAccepted],
				SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 2 AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate THEN 
					1
					ELSE 0
					END) AS [Hired],
				SUM(CASE WHEN SS.ActionID >= 8 AND MS.ActionTaken = 8 THEN 
					1
					ELSE 0
					END) AS NotSubmitted,
				SUM(CASE WHEN SS.ActionID >= 9 AND MS.ActionTaken = 9 THEN 
					1
					ELSE 0
					END) AS Rejected,
				SUM(CASE WHEN SS.ActionID >= 10 AND MS.ActionTaken = 10 THEN 
					1
					ELSE 0
					END) AS Withdraw,
				SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11) AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate THEN 
					1
				ELSE 0
				END) AS [Concluded]				
			FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN SingleSelection  SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				LEFT JOIN MultipleSelection MsAction WITH (NOLOCK) ON MsAction.SelectionID = S.SelectionID AND MsAction.ActionTaken=3
				LEFT JOIN UserMaster um ON um.UserID = MsAction.UserID
				LEFT JOIN MultipleSelection MShort WITH (NOLOCK) ON MShort.SelectionID = S.SelectionID AND  MShort.ActionTaken=4

				LEFT JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                LEFT JOIN OfferAcceptedTxn  OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
                LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
			WHERE um.UserID IN(SELECT USERID FROM UserMAster WITH(NOLOCK) WHERE ROLEID IN(8,35,36)  and isActive = 1  )
				 AND ((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)				 
				
				OR (SS.ActionID = 7
					AND Ms.actionTaken = 7
				   AND OAM.HiringStatusID = 1
				   AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)
				OR (SS.ActionID >= 5
					AND MS.ActionTaken = 5
					AND SS.ActionID NOT IN(8, 9, 10)
					AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate)
				 OR (SS.ActionID = 7
				     AND Ms.actionTaken = 7
				     AND OAM.HiringStatusID = 2
				     AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate)
				--AND RM.ClientID<>@InHouseClientID
				)
				GROUP BY s.RequirementID,
                 um.UserID;
             --============================================================			   
            --Assistant Team Lead and Team Lead
            --Assistant Team Lead and Team Lead
   --         INSERT INTO #DailyReport
			--SELECT s.RequirementID,
			--	um.UserID,
			--	SUM(CASE WHEN Ms.ActionTaken = 1 THEN 
			--			1 
			--		ELSE 0
			--		END) AS Assessment,
			--	SUM(CASE WHEN Ms.ActionTaken = 2 THEN 
			--		1
			--		ELSE 0
			--		END) AS Prospective,
			--	SUM(CASE WHEN SS.ActionID = 3 AND SM.SubmissionStatus = 1 THEN 
			--		1
			--		ELSE 0
			--		END) AS ReadyToSubmit,
			--	SUM(CASE WHEN Ms.ActionTaken = 3 AND SS.ActionID >= 3 AND SM.SubmissionStatus = 2 THEN 
			--		1
			--		ELSE 0
			--		END) AS Submission,
			--	SUM(CASE WHEN MS.ActionTaken = 4 AND SS.ActionID >= 4 THEN 
			--		1
			--		ELSE 0
			--		END) AS Shortlisted,
			--	SUM(CASE WHEN SS.ActionID >= 5 AND MS.ActionTaken = 5 AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate THEN 
			--		1
			--		ELSE 0
			--		END) AS Interview,
			--	SUM(CASE WHEN MS.ActionTaken = 6 THEN 
			--		1
			--		ELSE 0
			--		END) AS [OfferReceived],
			--	SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 1 AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate THEN 
			--		1
			--		ELSE 0
			--		END) AS [OfferAccepted],
			--	SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND OAM.HiringStatusID = 2 AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate THEN 
			--		1
			--		ELSE 0
			--		END) AS [Hired],
			--	SUM(CASE WHEN SS.ActionID >= 8 AND MS.ActionTaken = 8 THEN 
			--		1
			--		ELSE 0
			--		END) AS NotSubmitted,
			--	SUM(CASE WHEN SS.ActionID >= 9 AND MS.ActionTaken = 9 THEN 
			--		1
			--		ELSE 0
			--		END) AS Rejected,
			--	SUM(CASE WHEN SS.ActionID >= 10 AND MS.ActionTaken = 10 THEN 
			--		1
			--		ELSE 0
			--		END) AS Withdraw,
			--	SUM(CASE WHEN SS.ActionID = 7 AND Ms.actionTaken = 7 AND EPSD.EmploymentProjectStatusMasterID NOT IN (1,10,11) AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate THEN 
			--		1
			--	ELSE 0
			--	END) AS [Concluded]				
			--FROM dbo.Selection S WITH (NOLOCK)
			--	INNER JOIN SingleSelection  SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
   --             INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
			--	LEFT JOIN MultipleSelection MsAction WITH (NOLOCK) ON MsAction.SelectionID = S.SelectionID AND MsAction.ActionTaken=3
			--	LEFT JOIN UserMaster um ON um.UserID = MS.UserID                
			--	LEFT JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
   --             LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				
   --             LEFT JOIN OfferAcceptedTxn  OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
   --             LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
   --             LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = Ms.MultipleSelectionID
   --             LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
   --             LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
   --             LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
   --             LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
			--	INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
			--WHERE um.UserID IN(SELECT USERID FROM UserMAster WITH(NOLOCK) WHERE ROLEID IN(13,14) )
			--	AND((CAST(MS.ActionTakenDate AS DATE) BETWEEN @StartDate AND @EndDate)
			--	OR (SS.ActionID = 7
			--		AND Ms.actionTaken = 7
			--	   AND OAM.HiringStatusID = 1
			--	   AND CAST(OAM.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate)
			--	OR (SS.ActionID >= 5
			--		AND MS.ActionTaken = 5
			--		AND SS.ActionID NOT IN(8, 9, 10)
			--		AND CAST(IM.InterviewDateTime AS DATE) BETWEEN @StartDate AND @EndDate)
			--	 OR (SS.ActionID = 7
			--	     AND Ms.actionTaken = 7
			--	     AND OAM.HiringStatusID = 2
			--	     AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN @StartDate AND @EndDate))
			--	--AND RM.ClientID<>@InHouseClientID				
			--	GROUP BY s.RequirementID,
   --             um.UserID;
		--============================================================
		--voice Message and call by users
		DECLARE @tblCall as Table(RequirementID INT,UserID INT,Calls INT,VoiceMessage INT)
		
		INSERT INTO @tblCall(RequirementID,UserID,Calls,VoiceMessage)
		SELECT RequirementID,UM.UserID, COUNT(0) AS Calls,SUM(CASE WHEN TemplateID IN(12, 19) THEN 1
					ELSE 0
                    END) AS VM
		FROM CallConversation CC WITH (NOLOCK)
			INNER JOIN CandidateCallConversationTxn CCT WITH (NOLOCK) ON CCT.CallConversationID = CC.CallConversationID
			INNER JOIN UserMaster UM WITH (NOLOCK) ON CCT.UserID = um.UserID and UM.IsActive = 1
        WHERE CandidateCallConversationDate >= @StartDate
			AND CandidateCallConversationDate <= @EndDate
			AND CCT.RequirementID IS NOT NULL
			AND um.RoleID in (8,35,36)--Jr. Recruiter, Recruiter,Sr. Recruiter,Ass. Team Lead,Team Lead
        GROUP BY RequirementID,UM.UserID	
		--============================================================			
		--Email by user
		DECLARE @tblEmail as Table(RequirementID INT,UserID INT,Emails INT)

		INSERT INTO @tblEmail(RequirementID,UserID,Emails)
		SELECT RequirementID,M.UserID,COUNT(0) 
		FROM EmailToCandidate etc WITH (NOLOCK)
		INNER JOIN EmailToCandidateTxn extx WITH (NOLOCK) ON extx.EmailToCandidateID = etc.EmailToCandidateID
        INNER JOIN UserMaster m WITH (NOLOCK) ON etc.UserID = m.UserID and m.IsActive = 1
		WHERE etc.EmailSentDate>=@StartDate
			AND etc.EmailSentDate <= @EndDate
			AND etc.RequirementID IS NOT NULL
			AND m.RoleID in (8,35,36)--Jr. Recruiter, Recruiter,Sr. Recruiter,Ass. Team Lead,Team Lead
		GROUP BY RequirementID,M.UserID	
		--============================================================
		
	DECLARE @Final AS TABLE(RequirementID INT,UserID INT)
	INSERT INTO @Final(RequirementID,UserID)
	SELECT dt.RequirementID,dt.UserID
		FROM #DailyReport dt 
	UNION 
		SELECT te.RequirementID,te.UserID
		FROM @tblEmail te 
	UNION 
		SELECT tc.RequirementID,tc.UserID
		FROM @tblCall tc 
		

		SELECT f.RequirementID
			,rm.RequirementCode
            ,jtm.JobTitleText
            ,users.DisplayUserName
            ,clm.ClientName
			,Keywords=REPLACE(STUFF(
                         (
                             SELECT 
							 ' '+LTRIM(RTRIM(str(ROW_NUMBER() OVER (ORDER BY RequirementSearchStringID DESC)))) +') ' + SearchString + '<br />'
                             FROM RequirementSearchString rss WITH (NOLOCK)
                             WHERE rss.RequirementID = f.RequirementID
							 ORDER BY RequirementSearchStringID DESC
                             FOR XML PATH(''), TYPE
                         ).value('.', 'NVARCHAR(MAX)'), 1, 1, ''), '<br />', CHAR(10))
			--,Keywords=STUFF(
   --                      (
   --                          SELECT DISTINCT
   --                                 ' '+ SearchString + '<br /> '
   --                          FROM RequirementSearchString rss WITH (NOLOCK)
   --                          WHERE rss.RequirementID = f.RequirementID
   --                          FOR XML PATH(''), TYPE
   --                      ).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
             ,AssignTR=ISNULL(STUFF(
                         (
                             SELECT ', '+DisplayUserName
                             FROM RequirementAssignTxn rat
                                  INNER JOIN UserMaster um WITH (NOLOCK) ON rat.UserID = um.UserID
                             WHERE rat.RequirementID = f.RequirementID
                                   AND IsRequirementAssignedActive = 1 AND RAT.RequirementAssignDate<=@startDate
                             FOR XML PATH(''), TYPE
                         ).value('.', 'NVARCHAR(MAX)'), 1, 2, ' '),'')
			 ,NewAssignTR=ISNULL(STUFF(
                         (
                             SELECT ', '+DisplayUserName
                             FROM RequirementAssignTxn rat
                                  INNER JOIN UserMaster um WITH (NOLOCK) ON rat.UserID = um.UserID
                             WHERE rat.RequirementID = f.RequirementID
                                   AND IsRequirementAssignedActive = 1 AND RAT.RequirementAssignDate>=@startDate AND RAT.RequirementAssignDate<=@EndDate
                             FOR XML PATH(''), TYPE
                         ).value('.', 'NVARCHAR(MAX)'), 1, 2, ' ') ,'') 
			,rm.CreatedDate
			,Assessment=ISNULL(Assessment,0)
			,Prospective=ISNULL(Prospective,0)
			,ReadyToSubmit=ISNULL(ReadyToSubmit,0)
			,Submission=ISNULL(submission.Counts,0)
			,Shortlisted=ISNULL(Shortlisted.Counts,0)
			,Interview=ISNULL(Interview.Counts,0)
			,OfferReceived =ISNULL(OfferReceived,0)
			,OfferAccepted=ISNULL(OfferAccepted,0)
			,Hired=ISNULL(Placement.Counts,0)
			,NotSubmitted=ISNULL(NotSubmitted,0)
			,Rejected=ISNULL(Rejected,0)
			,Withdraw=ISNULL(Withdraw,0)
			,Concluded=ISNULL(Concluded,0)
			,Calls=ISNULL(cls.Calls,0)
			,VoiceMessage=ISNULL(cls.VoiceMessage,0)
			,Emails=ISNULL(email.Emails,0)
			,users.UserEmail
			,users.UserID
		FROM @Final f		
		LEFT JOIN #DailyReport dt ON f.RequirementID=dt.RequirementID AND dt.UserID=f.UserID
		LEFT JOIN @tblEmail email ON email.RequirementID=f.RequirementID AND email.UserID=f.UserID
		LEFT JOIN @tblCall  cls ON cls.RequirementID=f.RequirementID AND cls.UserID=f.UserID
		INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=f.RequirementID
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
        INNER JOIN ClientMaster clm WITH (NOLOCK) ON clm.ClientID = rm.ClientID
        INNER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rm.RequirementID = rut.RequirementID		
		INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = rut.SDMID
        INNER JOIN UserMaster users WITH (NOLOCK) ON users.UserID = f.UserID
		LEFT JOIN( SELECT COUNT(MS.SelectionID) AS Counts, SS.RequirementID,MSAction.UserID
					FROM MultipleSelection MS WITH (NOLOCK)
                    INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                    INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                    INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                    INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3
						AND MSAction.SelectionID = Ms.SelectionID
                 	INNER JOIN RequirementMaster RM WITH(NOLOCK)
						ON rm.RequirementID=SS.RequirementID					
					AND  Ms.CompanyID = @CompanyID
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                       AND SM.SubmissionStatus = 2
                       AND SS.CandidateID NOT IN(SELECT CandidateID FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID = 18)
					 GROUP BY MSAction.UserID,SS.RequirementID
			)submission ON submission.UserID=users.UserID AND submission.RequirementID=f.RequirementID
		--shortlisted
          --shortlisted
                LEFT JOIN(
                 SELECT COUNT(MS.SelectionID) AS Counts,
                        MSAction.UserID,SS.RequirementID
                 FROM MultipleSelection MS WITH (NOLOCK)
                      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID 
					  INNER JOIN RequirementMaster RM WITH(NOLOCK)
							ON rm.RequirementID=SS.RequirementID

                 WHERE Ms.CompanyID = @CompanyID
                       AND Ms.ActionTaken = 4
                       AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
                       AND SS.CandidateID NOT IN
                 (
                     SELECT CandidateID
                     FROM CandidatePortal WITH (NOLOCK)
                     WHERE PortalNameID = 18
                 )
                 GROUP BY MSAction.UserID,SS.RequirementID
             ) Shortlisted ON Shortlisted.UserID = um.UserID AND Shortlisted.RequirementID=f.RequirementID
			 LEFT JOIN(                 
                 SELECT COUNT(MS.SelectionID) AS Counts,MSAction.UserID,SS.RequirementID
                 FROM MultipleSelection MS WITH (NOLOCK)
                      INNER JOIN InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
                      INNER JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
                      INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
                      INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
                      INNER JOIN ( SELECT ID.InterviewDetailID, ID.InterviewID, ROW_NUMBER() OVER(PARTITION BY ID.InterviewID ORDER BY ID.InterviewDetailID desc) srno,InterviewDateTime
						FROM InterviewDetail ID WITH (NOLOCK) 
						) IDtl ON IDtl.InterviewID = IM.InterviewID AND IDtl.srno = 1
                 	INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=SS.RequirementID
					WHERE Ms.CompanyID = @CompanyID
                       AND IDtl.InterviewDateTime BETWEEN @StartDate AND @EndDate
                       AND Ms.ActionTaken = 5
                       AND SS.CandidateID NOT IN ( SELECT CandidateID FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID = 18)
                 GROUP BY MSAction.UserID,SS.RequirementID
             ) Interview ON Interview.UserID=users.UserID AND Interview.RequirementID=f.RequirementID
			  ----Placement
			LEFT JOIN( SELECT COUNT(S.SelectionID) AS Counts,MSAction.UserID,S.RequirementID
					FROM dbo.Selection AS S WITH (NOLOCK)
                    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                    INNER JOIN multipleselection MSAction WITH (NOLOCK) ON MSAction.ActionTaken = 3 AND MSAction.SelectionID = Ms.SelectionID
                    INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                    LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                    LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                 	INNER JOIN RequirementMaster RM WITH(NOLOCK) ON rm.RequirementID=S.RequirementID
					WHERE Ms.CompanyID = @CompanyID
                       AND SS.ActionID = 7
                       AND Ms.ActionTaken = 7
                       AND OAM.HiringStatusID = 2
                       AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
                       AND S.CandidateID NOT IN (SELECT CandidateID FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID = 18)
                 GROUP BY MSAction.UserID,S.RequirementID
             ) Placement ON Placement .UserID=users.UserID AND Placement .RequirementID=f.RequirementID--end of placement	
		ORDER BY um.UserID,users.DisplayUserName ASC
    
		
		SELECT um.UserID,um.UserEmail as UserEmail,um.DisplayUserName as RecruiterName,CONCAT(TeamLead.UserEmail,';',SDM.UserEmail)as EmailCC
		FROM usermaster um with(nolock)
		INNER JOIN UserReportAuthority ReportTeamLead with(nolock) ON ReportTeamLead.UserID=UM.userID
		INNER JOIN usermaster TeamLead with(nolock) ON TeamLead.UserID=ReportTeamLead.ParentUserID
		INNER JOIN UserReportAuthority ReportSDM with(nolock) ON ReportSDM.UserID=TeamLead.userID
		INNER JOIN usermaster SDM with(nolock) ON SDM.UserID=ReportSDM.ParentUserID
		INNER JOIN (select userID FROM @Final F 
			group by userID
		) final ON final.UserID = um.UserID

		--SELECT DISTINCT rut.SDMID,um.UserEmail 
		--FROM @Final F
		--INNER JOIN RequirementUserTxn rut WITH (NOLOCK) ON rut.RequirementID = F.RequirementID		
		--INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = rut.SDMID
		

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

