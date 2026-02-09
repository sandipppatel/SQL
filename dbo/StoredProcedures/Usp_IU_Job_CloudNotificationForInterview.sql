

CREATE PROCEDURE [Usp_IU_Job_CloudNotificationForInterview]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 23/11/2017
--	Description	:  It fetch candidate list whom apply on job from career site. It is used for SQL Job schedule, this job should run in Morning or After 12 PM .

/*  Select * from CloudNotification Where NotificationID in (2,3)
	Parameters	: EXEC  [dbo].[Usp_IU_Job_CloudNotificationForInterview]
*/

--=============================================
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;

             ----  Below Time make for Domestic SourcProsIndia Appliaction. 
             --DECLARE @Time DATETIME = CONVERT(VARCHAR(20), DATEADD(MI, 30, DATEADD(hh, 5, GETUTCDATE())), 113);
             ----  Below Time make for US SourcePros Appliaction. 
             DECLARE @Time DATETIME= GETDATE();
             WITH AD
                  AS (SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode,
                             IM.InterviewDateTime AS NotificationRequestDateTime,
                             2 NotificationID
                      FROM InterviewMaster IM WITH (NOLOCK)
                           INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           CROSS APPLY
                      (
                          SELECT UT.TokenID,
                                 UT.UserId
                          FROM UserTokenTxn UT WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
                                                                         AND um.IsActive = 1
                                                                         AND (RUT.TeamLead = UM.UserID
																OR RUT.AccountManager = UM.UserID)
                      ) xx
                       WHERE (DATENAME(DW, @Time) = 'Friday'
                                 AND CONVERT(DATE, IM.InterviewDateTime) = CONVERT(DATE, DATEADD(DAY, 3, @Time)))
                                OR (DATENAME(DW, @Time) != 'Friday'
                                    AND CONVERT(DATE, IM.InterviewDateTime) = CONVERT(DATE, DATEADD(DAY, 1, @Time)))     -----------  Get Current Date Value (Means Job should run in Morning or After 12 PM )
                           AND IM.InterviewResultID NOT IN(5) -- 5 = Cancelled  

					  UNION ALL

					  SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode,
                             IM.InterviewDateTime AS NotificationRequestDateTime,
                             3 NotificationID
                      FROM InterviewMaster IM WITH (NOLOCK)
                           INNER JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
                           INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           CROSS APPLY
                      (
                          SELECT UT.TokenID,
                                 UT.UserId
                          FROM UserTokenTxn UT WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
                                                                         AND um.IsActive = 1
                                                                         AND (RUT.TeamLead = UM.UserID
																OR RUT.AccountManager = UM.UserID)
                      ) xx
                       WHERE CONVERT(DATE, IM.InterviewDateTime) = CONVERT(DATE, @Time)
                           AND IM.InterviewResultID NOT IN(5) -- 5 = Cancelled  
                  )
                  INSERT INTO [dbo].CloudNotification
                  (IsSend,
                   UserID,
                   CandidateID,
                   CandidateName,
                   RequirementID,
                   RequirementCode,
                   NotificationRequestDateTime,
                   NotificationID
                  )
                         --SELECT IsSend,
                         --       UserID,
                         --       CandidateID,
                         --       CandidateName,
                         --       RequirementID,
                         --       RequirementCode,
                         --       DATEADD(MINUTE, -60, NotificationRequestDateTime) AS NotificationRequestDateTime,
                         --       2 AS NotificationID
                         --FROM AD
                         --WHERE CONVERT(DATE, NotificationRequestDateTime) = CONVERT(DATE, @Time)
                         --UNION ALL
					SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                DATEADD(HOUR, -1, NotificationRequestDateTime) AS NotificationRequestDateTime,
                                8 AS NotificationID
                         FROM AD
                         WHERE NotificationID = 3
                         UNION ALL
                         SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                DATEADD(HOUR, 3, NotificationRequestDateTime) AS NotificationRequestDateTime,
                                3 AS NotificationID
                         FROM AD
                         WHERE NotificationID = 3
                         UNION ALL
                         SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                CONVERT( VARCHAR(10), @Time, 126)+' 15:00:00.000' AS NotificationRequestDateTime,
                                2 AS NotificationID
                         FROM AD
					WHERE NotificationID = 2
                         --WHERE CONVERT(DATE, NotificationRequestDateTime) = CONVERT(DATE, DATEADD(DAY, 1, @Time));
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

