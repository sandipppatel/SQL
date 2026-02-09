CREATE PROCEDURE [Usp_ML_Get_EmployeeWorkStatisticsData]
/*
-- =============================================
-- Author		:  SANDIP PATEL  
-- Create date	: 05-Apr-2019
-- Description	: Summary for employee work statistics 
    EXEC [Usp_ML_Get_EmployeeWorkStatistics_Local] 0, '2018-01-01', '2019-8-30', 8
	   8	 = Recruiter  and 14	= Team Leader
-- =============================================
DECLARE 
*/
@JobTitleID INT      = 0,
@SDT        DATETIME = NULL,-- '2019-01-01',
@EDT        DATETIME =  NULL, --'2019-06-30',
@RoleID	  INT  = 0
  AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             --IF @JobTitleID = 0
             --    BEGIN
                     --SELECT [RequirementID],
                     --       pvt.UserID,
                     --(
                     --    SELECT TOP 1 DisplayUserName
                     --    FROM UserMaster U WITH (NOLOCK)
                     --    WHERE U.UserID = pvt.UserID
                     --) UserName,
                     --       isnull([Assessment], 0) [Assessment],
                     --       isnull([Prospective], 0) [Prospective],
                     --       isnull([Submission], 0) [Submission],
                     --       isnull([Shortlisted], 0) [Shortlisted],
                     --       isnull([Interview], 0) [Interview],
                     --       isnull([Offer Received], 0) [Offer Received],
                     --       isnull([Offer Accepted], 0) [Offer Accepted],
                     --       isnull([Not Submitted], 0) [Not Submitted],
                     --       isnull([Rejected], 0) [Rejected],
                     --       isnull([Withdraw], 0) [Withdraw] INTO #UserWiseRequirementActionTaken
                     --FROM
                     --(
                     --    SELECT s.RequirementID,
                     --           CASE
                     --               WHEN AM.ActionID = 7
                     --               THEN
                     --    (
                     --        SELECT COUNT(1)
                     --        FROM Selection S1
                     --             INNER JOIN MultipleSelection MS1 ON S1.SelectionID = MS1.SelectionID
                     --             LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS1.MultipleSelectionID
                     --             LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                     --        WHERE S1.RequirementID = S.RequirementID
                     --              AND MS1.ActionTaken = 7
                     --              AND OAM.HiringStatusID = 2
                     --              AND MS1.UserID = MS.UserID
                     --              AND S1.SelectionID = S1.SelectionID
                     --    )
                     --               ELSE COUNT(1)
                     --           END CNT,
                     --           AM.ActionName,
                     --           MS.UserID
                     --    FROM ActionMaster AM WITH (NOLOCK)
                     --         INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.ActionID = AM.ActionID
                     --         INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID
                     --                                                          --AND ss.ActionID = Ms.ActionTaken
                     --         INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                     --         LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID
                     --    WHERE UM.RoleID IN(8, 14, 17)
                     --         AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(@SDT AS DATE) AND CAST(@EDT AS DATE)
                     --    GROUP BY AM.ActionID,
                     --             AM.ActionName,
                     --             s.RequirementID,
                     --             MS.UserID,
                     --             MS.ActionTaken
                     --) src PIVOT(MAX(CNT) FOR Actionname IN([Assessment],
                     --                                       [Prospective],
                     --                                       [Submission],
                     --                                       [Shortlisted],
                     --                                       [Interview],
                     --                                       [Offer Received],
                     --                                       [Offer Accepted],
                     --                                       [Not Submitted],
                     --                                       [Rejected],
                     --                                       [Withdraw])) AS pvt
                     --GROUP BY RequirementID,
                     --         UserID,
                     --         [Assessment],
                     --         [Prospective],
                     --         [Submission],
                     --         [Shortlisted],
                     --         [Interview],
                     --         [Offer Received],
                     --         [Offer Accepted],
                     --         [Not Submitted],
                     --         [Rejected],
                     --         [Withdraw];

                     ----UNION ALL
                     ----		Select [RequirementID], pvt.UserID,  (Select top 1 DisplayUserName from UserMaster U WITH(NOLOCK) WHERE U.UserID = pvt.UserID) UserName
                     ----   , isnull([Assessment],0) [Assessment],isnull([Prospective],0)[Prospective],isnull([Submission],0)[Submission],
                     ----isnull([Shortlisted],0)[Shortlisted],isnull([Interview],0)[Interview],isnull([Offer Received],0)[Offer Received],isnull([Offer Accepted],0)[Offer Accepted],
                     ----isnull([Not Submitted],0)[Not Submitted],isnull([Rejected],0)[Rejected],isnull([Withdraw],0)[Withdraw]
                     ----From
                     ----(
                     ----Select s.RequirementID ,COUNT(1)CNT, AM.ActionName, 
                     ----   CASE WHEN MS.ActionTaken > 1 then AssMS.UserID ELSE MS.UserID END  UserID
                     ----   from ActionMaster AM WITH(NOLOCK)
                     ----	INNER JOIN  SingleSelection SS WITH(NOLOCK) on SS.ActionID = AM.ActionID
                     ----	INNER JOIN MultipleSelection MS WITH(NOLOCK) on Ms.SelectionID=SS.SelectionID and ss.ActionID=Ms.ActionTaken
                     ----	INNER JOIN Selection S  WITH(NOLOCK) on S.SelectionID = SS.SelectionID
                     ----	LEFT JOIN MultipleSelection AssMS WITH (NOLOCK)
                     ----		 ON AssMS.SelectionID=S.SelectionID AND AssMS.ActionTaken = 1
                     ----	  LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = AssMS.UserID
                     ----		 Where UM.RoleID  in (10)
                     ---- group by  AM.ActionID, AM.ActionName,  s.RequirementID, AssMS.UserID,  MS.UserID, MS.ActionTaken
                     ----)src
                     ----PIVOT
                     ----(
                     ----	max(CNT) For Actionname in ([Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw])
                     ----)	AS pvt 
                     ----Group  by  RequirementID, UserID ,[Assessment],[Prospective],[Submission],[Shortlisted],[Interview],[Offer Received],[Offer Accepted],[Not Submitted],[Rejected],[Withdraw]
                     -----------------------------------------------------------------------------------------------------
             
				    SELECT [RequirementID],
						 pvt.UserID,
				    (
					   SELECT TOP 1 DisplayUserName
					   FROM UserMaster U WITH (NOLOCK)
					   WHERE U.UserID = pvt.UserID
				    ) UserName,
						 isnull([Assessment], 0) [Assessment],
						 isnull([Prospective], 0) [Prospective],
						 isnull([Submission], 0) [Submission],
						 isnull([Shortlisted], 0) [Shortlisted],
						 isnull([Interview], 0) [Interview],
						 isnull([Offer Received], 0) [Offer Received],
						 isnull([Offer Accepted], 0) [Offer Accepted],
						 isnull([Not Submitted], 0) [Not Submitted],
						 isnull([Rejected], 0) [Rejected],
						 isnull([Withdraw], 0) [Withdraw] INTO #UserWiseRequirementActionTaken
				    FROM
				    (
					   SELECT s.RequirementID,
							CASE
							    WHEN AM.ActionID = 7
							    THEN
					   (
						  SELECT COUNT(1)
						  FROM Selection S1 WITH (NOLOCK)
							  INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON S1.SelectionID = MS1.SelectionID
							  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS1.MultipleSelectionID
							  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
						  WHERE S1.RequirementID = S.RequirementID
							   AND MS1.ActionTaken = 7
							   AND OAM.HiringStatusID = 2
							   AND MS1.UserID = MS.UserID
					   )
							    ELSE COUNT(1)
							END CNT,
							AM.ActionName,
							MS.UserID
					   FROM Selection S WITH (NOLOCK)
						   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID
						   INNER JOIN ActionMaster AM WITH (NOLOCK) ON AM.ActionID = MS.ActionTaken
						   LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID
						   INNER JOIN UserRoles UR WITH(NOLOCK)
								 ON  UR.UserID=UM.UserID
							 INNER JOIN RoleMaster RM 
								 ON  rm.RoleID=ur.RoleID

					   WHERE UR.RoleID IN(2, 8, 14, 17, 35,36,13)
						   --AND requirementid = 55301
					    AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(@SDT AS DATE) AND CAST(@EDT AS DATE)
					   GROUP BY AM.ActionID,
							  AM.ActionName,
							  s.RequirementID,
							  MS.UserID,
							  MS.ActionTaken
					   
					   
					   UNION
					   SELECT s.RequirementID,
							CASE
							    WHEN AM.ActionID = 7
							    THEN
									   (
										  SELECT COUNT(1)
										  FROM Selection S1
											  INNER JOIN MultipleSelection MS1 ON S1.SelectionID = MS1.SelectionID
											  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS1.MultipleSelectionID
											  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
										  WHERE S1.RequirementID = S.RequirementID
											   AND MS1.ActionTaken = 7
											   AND OAM.HiringStatusID = 2
											   AND MS1.UserID = MS.UserID
									   )
							    ELSE COUNT(1)
							END CNT,
							AM.ActionName,
							UserID = XX.UserID
					   FROM ActionMaster AM WITH (NOLOCK)
						   LEFT JOIN MultipleSelection MS WITH (NOLOCK) ON AM.ActionID = MS.ActionTaken
						   LEFT JOIN Selection S WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID
						   LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = MS.UserID
						   LEFT JOIN
								    (
									   SELECT M1.UserID,
											SE1.SelectionID
									   FROM Selection SE1 WITH (NOLOCK)
										   INNER JOIN MultipleSelection m1 WITH (NOLOCK) ON SE1.SelectionID = M1.SelectionID
										   INNER JOIN UserMaster U1 WITH (NOLOCK) ON M1.UserID = U1.UserID
									   WHERE --SE1.RequirementID = 55301 AND 
									   M1.ActionTaken = 3
									   AND CAST(m1.ActionTakenDate AS DATE) BETWEEN CAST(@SDT AS DATE) AND CAST(@EDT AS DATE)
								    ) XX ON XX.SelectionID = S.SelectionID
					   WHERE --s.RequirementID = 55301 AND 
						    mS.ActionTaken > 3
						    AND CAST(MS.ActionTakenDate AS DATE) BETWEEN CAST(@SDT AS DATE) AND CAST(@EDT AS DATE)
					   GROUP BY AM.ActionID,
							  AM.ActionName,
							  s.RequirementID,
							  XX.UserID,
							  MS.UserID,
							  MS.ActionTaken
				    ) src PIVOT(MAX(CNT) FOR Actionname IN([Assessment],
												   [Prospective],
												   [Submission],
												   [Shortlisted],
												   [Interview],
												   [Offer Received],
												   [Offer Accepted],
												   [Not Submitted],
												   [Rejected],
												   [Withdraw])) AS pvt
				    GROUP BY RequirementID,
						   UserID,
						   [Assessment],
						   [Prospective],
						   [Submission],
						   [Shortlisted],
						   [Interview],
						   [Offer Received],
						   [Offer Accepted],
						   [Not Submitted],
						   [Rejected],
						   [Withdraw];


    ---------------------------------------------------------------------------------------------------------------------------------------------------
                     ;WITH CTE
                          AS(SELECT VR.RequirementID,
                                    RequirementCode,
                                    RM.JobTitleID,
                                    JTM.JobTitleText,
                                    RD.CreatedDate,
                                    UM.DisplayUserName AS ReqCreatedBy,
                                    RAT.RequirementAssignDate,
                                    AUM.DisplayUserName AS ReqAssignToUser,
                                    VR.UserID,
                                    VR.UserName AS ActionTakenBy,
                                    UR.RoleID,
                                    FirstEmailSentDatetime =
                             (
                                 SELECT TOP 1 EmailSentDate
                                 FROM EmailToCandidate WITH (NOLOCK)
                                 WHERE RequirementID = rm.RequirementID
                                       AND UserID = ISNULL(aum.UserID, VR.UserID)
                                 ORDER BY EmailSentDate ASC
                             ),
                                    FirstSearchDatetime =
                             (
                                 SELECT TOP 1 CreatedDate
                                 FROM RequirementSearchString WITH (NOLOCK)
                                 WHERE RequirementID = rm.RequirementID
                                       AND UserID = ISNULL(aum.UserID, VR.UserID)
                                 ORDER BY CreatedDate ASC
                             ),
                                    FirstCallDatetime =
                             (
                                 SELECT TOP 1 CandidateCallConversationDate
                                 FROM CandidateCallConversationTxn cc WITH (NOLOCK)
                                 WHERE cc.RequirementID = rm.RequirementID
                                       AND CC.UserID = ISNULL(aum.UserID, VR.UserID)
                                 ORDER BY CandidateCallConversationDate ASC
                             ),
					          FirstAssingDate =
                             (
                                 SELECT TOP 1 Ms.ActionTakenDate
                                 FROM Selection cc WITH (NOLOCK)
							 inner join MultipleSelection MS WITH(NOLOCK) ON CC.SelectionID = MS.SelectionID
                                 WHERE cc.RequirementID = rm.RequirementID
                                       AND Ms.UserID = ISNULL(aum.UserID, VR.UserID)
                                 ORDER BY Ms.ActionTakenDate ASC
                             ),
                                    FirstSMSDatetime =
                             (
                                 SELECT TOP 1 SMSDateTime
                                 FROM SMSMaster SMS WITH (NOLOCK)
                                 WHERE SMS.RequirementID = RM.RequirementID
                                       AND SMS.UserID = ISNULL(aum.UserID, VR.UserID)
                                 ORDER BY SMSDateTime ASC
                             ),
                                    TotalReadEmail =
                             (
                                 SELECT COUNT(1)
                                 FROM EmailToCandidateTxn ECT WITH (NOLOCK)
                                      INNER JOIN EmailToCandidate EC WITH (NOLOCK) ON ECT.EmailToCandidateID = EC.EmailToCandidateID
                                      INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.RequirementID = EC.RequirementID
                                      INNER JOIN EmailToCandidateReadFlag ECR WITH (NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
                                      INNER JOIN vw_CandidateBasicDetail CM1 WITH (NOLOCK) ON CM1.CandidateID = ECT.CandidateID
                                 WHERE EC.RequirementID = RM.RequirementID
                                       AND EC.UserID = VR.UserId
                                       AND CAST(EC.EmailSentDate AS  DATE) BETWEEN CAST(@SDT AS DATE) AND CAST(@EDT AS DATE)
                             ),
                                    TotalReplyEmail =
                             (
                                 SELECT COUNT(1) AS TotalReadEmails
                                 FROM EmailReceiveFromSvcMaster ER WITH (NOLOCK)
                                      INNER JOIN EmailSendReceiveTxn ESRT WITH (NOLOCK) ON ER.EmailReceiveFromSvcID = ESRT.EmailReceiveFromSvcID
                                      INNER JOIN EmailToCandidateTxn ECT WITH (NOLOCK) ON ESRT.EmailToCandidateTxnID = ECT.EmailToCandidateTxnID
                                      INNER JOIN EmailToCandidate EC WITH (NOLOCK) ON ECT.EmailToCandidateID = EC.EmailToCandidateID
                                      INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.RequirementID = EC.RequirementID
                                      INNER JOIN EmailToCandidateReadFlag ECR WITH (NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
                                      INNER JOIN vw_CandidateBasicDetail CM1 WITH (NOLOCK) ON CM1.CandidateID = ECT.CandidateID
                                 WHERE EC.RequirementID = RM.RequirementID
                                       AND EC.UserID = VR.UserId
                                       AND CAST(EC.EmailSentDate AS DATE) BETWEEN CAST(@SDT AS DATE) AND CAST(@EDT AS DATE)
                             ),
                                    NoOfTimeSearch =
                             (
                                 SELECT COUNT(1)
                                 FROM RequirementSearchString RSS WITH (NOLOCK)
                                 WHERE RSS.RequirementID = RM.RequirementID
                                       AND RSS.UserID = VR.UserId
                             ),
                                    VR.Assessment,
                                    VR.Prospective,
                                    VR.Submission,
                                    VR.Shortlisted,
                                    VR.Interview,
                                    VR.[Offer Received],
                                    VR.[Offer Accepted],
                                    VR.[Not Submitted],
                                    VR.Rejected,
                                    VR.Withdraw
                             FROM #UserWiseRequirementActionTaken VR WITH (NOLOCK)
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON VR.RequirementID = RM.RequirementID
                                  --INNER JOIN UserMaster MSUM WITH (NOLOCK) ON vr.UserID = MSUM.UserID
						    INNER JOIN UserRoles UR WITH(NOLOCK)
							 ON  UR.UserID=vr.UserID
						    INNER JOIN RoleMaster Rol WITH(NOLOCK)
							 ON  rol.RoleID=ur.RoleID	


                                  INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                                  INNER JOIN UserMaster um WITH (NOLOCK) ON RM.CreatedBy = UM.UserID
                                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                                  LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
                                                                                      AND RAT.UserID = UR.UserID
                                  LEFT JOIN UserMaster AUM WITH (NOLOCK) ON RAT.UserID = AUM.UserID
						    WHERE ((@JobTitleID > 0 and RM.JobTitleID = @JobTitleID)
								    OR(@JobTitleID = 0 and 1 = 1))
								    and UR.RoleID  IN (8,14,35,36,13)
						    ),
                          ATT
                          AS(SELECT *,
                                    DATEDIFF(MINUTE, CreatedDate, FirstEmailSentDatetime) C1,
                                    DATEDIFF(MINUTE, CreatedDate, FirstSearchDatetime) C2,
                                    DATEDIFF(MINUTE, CreatedDate, FirstCallDatetime) C3,
                                    DATEDIFF(MINUTE, CreatedDate, FirstSMSDatetime) C4
                             FROM CTE WITH (NOLOCK))

					 SELECT  @JobTitleID JobTitleText,
                                 UM.DisplayUserName AS ActionTakenBy,
                                 CASE WHEN (ATT.UserID IS NULL) THEN 0 ELSE COUNT(1) END UserWorkedReqCnt,                                 
                                 SUM(ISNULL(ATT.TotalReadEmail, 0)) TotalReadEmail,
                                 SUM(ISNULL(ATT.TotalReplyEmail, 0)) TotalReplyEmail,
                                 SUM(ISNULL(ATT.NoOfTimeSearch, 0)) NoOfTimeSearch,
                                 SUM(ISNULL(Assessment, 0)) Assessment,
                                 SUM(ISNULL(Prospective, 0)) Prospective,
                                 SUM(ISNULL(Submission, 0)) Submission,
                                 SUM(ISNULL(Shortlisted, 0)) Shortlisted,
                                 SUM(ISNULL(Interview, 0)) Interview,
                                 SUM(ISNULL([Offer Received], 0)) [Offer Received],
                                 SUM(ISNULL([Offer Accepted], 0)) [Offer Accepted],
                                 SUM(ISNULL([Not Submitted], 0)) [Not Submitted],
                                 SUM(ISNULL(Rejected, 0)) Rejected,
                                 SUM(ISNULL(Withdraw, 0)) Withdraw,
                                 SUM(ISNULL(C1, 0)) FirstEmailSentDatetime,
                                 SUM(ISNULL(C2, 0)) FirstSearchDatetime,
                                 SUM(ISNULL(C3, 0)) FirstCallDatetime,
                                 SUM(ISNULL(C4, 0)) FirstSMSDatetime
						   --MIN(FirstAssingDate) FirstAssingDate
						   ,UM.UserID
						   ,(((YEAR(GETDATE()) - YEAR(UAF.UserActiveFromDate)) * 12) + ((MONTH(GETDATE()) - MONTH(UAF.UserActiveFromDate)))) AS Months
						   , RM.RoleName
						   , CASE WHEN EXISTS(SELECT 1 FROM UserAttendance UA WITH (NOLOCK) WHERE UA.UserID = UM.UserID AND CAST(InTime AS DATE) = CAST(GETDATE() AS DATE) AND OutTime IS NULL) THEN 1 ELSE 0 END AS IsOnline
                          FROM UserMaster UM WITH (NOLOCK)
					 INNER JOIN (SELECT UserID, MAX(UserActiveFromDate) AS UserActiveFromDate 
								FROM UserActiveFrom WITH (NOLOCK) GROUP BY UserID) UAF ON UM.UserID = UAF.UserID
				      --INNER JOIN RoleMaster RM WITH (NOLOCK) ON UM.RoleID = RM.RoleID
					 INNER JOIN UserRoles UR WITH(NOLOCK)
							 ON  UR.UserID=UM.UserID
					 INNER JOIN RoleMaster RM WITH(NOLOCK)
							 ON  rm.RoleID=ur.RoleID			      
					 LEFT JOIN ATT WITH (NOLOCK)  ON UM.UserID = ATT.UserID
					 WHERE  UM.IsActive = 1 AND UR.RoleID  IN (8,14,35,36,13)
                          GROUP BY 
                                   UM.DisplayUserName, UM.UserID, ATT.UserID,UAF.UserActiveFromDate, RM.RoleName
                          ORDER BY UM.DisplayUserName, UM.UserID;
                     DROP TABLE #UserWiseRequirementActionTaken;
                 --END;
             --ELSE
             --    BEGIN
             --        WITH CTE
             --             AS(SELECT VR.RequirementID,
             --                       RequirementCode,
             --                       RM.JobTitleID,
             --                       JTM.JobTitleText,
             --                       RD.CreatedDate,
             --                       UM.DisplayUserName AS ReqCreatedBy,
             --                       RAT.RequirementAssignDate,
             --                       AUM.DisplayUserName AS ReqAssignToUser,
             --                       VR.UserID,
             --                       VR.UserName AS ActionTakenBy,
             --                       msum.RoleID,
             --                       FirstEmailSentDatetime =
             --                (
             --                    SELECT TOP 1 EmailSentDate
             --                    FROM EmailToCandidate WITH (NOLOCK)
             --                    WHERE RequirementID = rm.RequirementID
             --                          AND UserID = ISNULL(aum.UserID, VR.UserID)
             --                    ORDER BY EmailSentDate ASC
             --                ),
             --                       FirstSearchDatetime =
             --                (
             --                    SELECT TOP 1 CreatedDate
             --                    FROM RequirementSearchString WITH (NOLOCK)
             --                    WHERE RequirementID = rm.RequirementID
             --                          AND UserID = ISNULL(aum.UserID, VR.UserID)
             --                    ORDER BY CreatedDate ASC
             --                ),
             --                       FirstCallDatetime =
             --                (
             --                    SELECT TOP 1 CandidateCallConversationDate
             --                    FROM CandidateCallConversationTxn cc WITH (NOLOCK)
             --                    WHERE cc.RequirementID = rm.RequirementID
             --                          AND CC.UserID = ISNULL(aum.UserID, VR.UserID)
             --                    ORDER BY CandidateCallConversationDate ASC
             --                ),
             --                       FirstSMSDatetime =
             --                (
             --                    SELECT TOP 1 SMSDateTime
             --                    FROM SMSMaster SMS WITH (NOLOCK)
             --                    WHERE SMS.RequirementID = RM.RequirementID
             --                          AND SMS.UserID = ISNULL(aum.UserID, VR.UserID)
             --                    ORDER BY SMSDateTime ASC
             --                ),
             --                       TotalReadEmail =
             --                (
             --                    SELECT COUNT(1)
             --                    FROM EmailToCandidateTxn ECT WITH (NOLOCK)
             --                         INNER JOIN EmailToCandidate EC WITH (NOLOCK) ON ECT.EmailToCandidateID = EC.EmailToCandidateID
             --                         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.RequirementID = EC.RequirementID
             --                         INNER JOIN EmailToCandidateReadFlag ECR WITH (NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
             --                         INNER JOIN vw_CandidateBasicDetail CM1 WITH (NOLOCK) ON CM1.CandidateID = ECT.CandidateID
             --                    WHERE EC.RequirementID = RM.RequirementID
             --                          AND EC.UserID = VR.UserId
             --                ),
             --                       TotalReplyEmail =
             --                (
             --                    SELECT COUNT(1) AS TotalReadEmails
             --                    FROM EmailReceiveFromSvcMaster ER WITH (NOLOCK)
             --                         INNER JOIN EmailSendReceiveTxn ESRT WITH (NOLOCK) ON ER.EmailReceiveFromSvcID = ESRT.EmailReceiveFromSvcID
             --                         INNER JOIN EmailToCandidateTxn ECT WITH (NOLOCK) ON ESRT.EmailToCandidateTxnID = ECT.EmailToCandidateTxnID
             --                         INNER JOIN EmailToCandidate EC WITH (NOLOCK) ON ECT.EmailToCandidateID = EC.EmailToCandidateID
             --                         INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON RM1.RequirementID = EC.RequirementID
             --                         INNER JOIN EmailToCandidateReadFlag ECR WITH (NOLOCK) ON ECT.EmailToCandidateTxnID = ECR.EmailToCandidateTxnID
             --                         INNER JOIN vw_CandidateBasicDetail CM1 WITH (NOLOCK) ON CM1.CandidateID = ECT.CandidateID
             --                    WHERE EC.RequirementID = RM.RequirementID
             --                          AND EC.UserID = VR.UserId
             --                ),
             --                       NoOfTimeSearch =
             --                (
             --                    SELECT COUNT(1)
             --                    FROM RequirementSearchString RSS WITH (NOLOCK)
             --                    WHERE RSS.RequirementID = RM.RequirementID
             --                          AND RSS.UserID = VR.UserId
             --                ),
             --                       VR.Assessment,
             --                       VR.Prospective,
             --                       VR.Submission,
             --                       VR.Shortlisted,
             --                       VR.Interview,
             --                       VR.[Offer Received],
             --                       VR.[Offer Accepted],
             --                       VR.[Not Submitted],
             --                       VR.Rejected,
             --                       VR.Withdraw
             --                FROM Beta_vw_UserWiseRequirementActionTaken VR WITH (NOLOCK)
             --                     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON VR.RequirementID = RM.RequirementID
             --                     INNER JOIN UserMaster MSUM WITH (NOLOCK) ON vr.UserID = MSUM.UserID
             --                     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
             --                     INNER JOIN UserMaster um WITH (NOLOCK) ON RM.CreatedBy = UM.UserID
             --                     INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
             --                     LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
             --                                                                         AND RAT.UserID = MSUM.UserID
             --                     LEFT JOIN UserMaster AUM WITH (NOLOCK) ON RAT.UserID = AUM.UserID
             --                WHERE RM.JobTitleID = @JobTitleID),
             --             ATT
             --             AS(SELECT *,
             --                       DATEDIFF(MINUTE, CreatedDate, FirstEmailSentDatetime) C1,
             --                       DATEDIFF(MINUTE, CreatedDate, FirstSearchDatetime) C2,
             --                       DATEDIFF(MINUTE, CreatedDate, FirstCallDatetime) C3,
             --                       DATEDIFF(MINUTE, CreatedDate, FirstSMSDatetime) C4
             --                FROM CTE WITH (NOLOCK))
             --             SELECT ATT.JobTitleText,
             --                    ATT.ActionTakenBy,
             --                    COUNT(1) UserWorkedReqCnt,
             --                    SUM(ATT.TotalReadEmail) TotalReadEmail,
             --                    SUM(ATT.TotalReplyEmail) TotalReplyEmail,
             --                    SUM(ATT.NoOfTimeSearch) NoOfTimeSearch,
             --                    SUM(Assessment) Assessment,
             --                    SUM(Prospective) Prospective,
             --                    SUM(Submission) Submission,
             --                    SUM(Shortlisted) Shortlisted,
             --                    SUM(Interview) Interview,
             --                    SUM([Offer Received]) [Offer Received],
             --                    SUM([Offer Accepted]) [Offer Accepted],
             --                    SUM([Not Submitted]) [Not Submitted],
             --                    SUM(Rejected) Rejected,
             --                    SUM(Withdraw) Withdraw,
             --                    SUM(C1) FirstEmailSentDatetime,
             --                    SUM(C2) FirstSearchDatetime,
             --                    SUM(C3) FirstCallDatetime,
             --                    SUM(C4) FirstSMSDatetime
             --             FROM ATT WITH (NOLOCK)
             --             GROUP BY ATT.JobTitleText,
             --                      ATT.ActionTakenBy
             --             ORDER BY ATT.ActionTakenBy;
             --    END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

