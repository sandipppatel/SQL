

CREATE PROCEDURE [Usp_IU_Job_CloudNotificationForHired]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 23/11/2017
--	Description	: Hired for this day.

/*  Select * from CloudNotification Where NotificationID in (2,3)
	Parameters	: EXEC  [dbo].[Usp_IU_Job_CloudNotificationForHired]
*/

--=============================================
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;

             ----  Below Time make for Domestic SourcProsIndia Appliaction. 
             ---- DECLARE @Time DATETIME = CONVERT(VARCHAR(20), DATEADD(MI, 30, DATEADD(hh, 5, GETUTCDATE())), 113);
             ----  Below Time make for US SourcePros Appliaction. 
             DECLARE @Time DATETIME= GETDATE();
             WITH AD
                  AS (SELECT DISTINCT 0 AS IsSend,
                             xx.UserId,
                             S.CandidateID,
                             isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                             rm.RequirementID,
                             rm.RequirementCode,
                             CONVERT( DATE, E.EmploymentStartDate) AS NotificationRequestDateTime,
                             0 NotificationID
                      FROM MultipleSelection MS WITH (NOLOCK)
                           INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                           INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                           INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                           INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                           INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                           INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                           INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                           INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                           INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
                           CROSS APPLY
                      (
                          SELECT UT.TokenID,
                                 UT.UserId
                          FROM UserTokenTxn UT WITH (NOLOCK)
                               INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
                                                                         AND um.IsActive = 1
                                                                         AND (RUT.TeamLead = UM.UserID
																or 
																RUT.AccountManager = UM.UserID)
                      ) xx
                      WHERE (DATENAME(DW, @Time) = 'Friday'
                                 AND CONVERT(DATE, E.EmploymentStartDate) = CONVERT(DATE, DATEADD(DAY, 3, @Time)))
                                OR (DATENAME(DW, @Time) != 'Friday'
                                    AND CONVERT(DATE, E.EmploymentStartDate) = CONVERT(DATE, DATEADD(DAY, 1, @Time)))  -----------  Get Current Date Value (Means Job should run in Morning or After 12 PM )
                           AND OAM.HiringStatusID = 2 ---- Hirring Status ID = 2 means Hired
                           AND MS.ActionTaken = 7)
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
                         --       CONVERT( VARCHAR(10), @Time, 126)+' 08:30:00.000' AS NotificationRequestDateTime,
                         --       5 AS NotificationID
                         --FROM AD
                         --WHERE CONVERT(DATE, NotificationRequestDateTime) = CONVERT(DATE, @Time)
                         --UNION ALL
                         --SELECT IsSend,
                         --       UserID,
                         --       CandidateID,
                         --       CandidateName,
                         --       RequirementID,
                         --       RequirementCode,
                         --       CONVERT( VARCHAR(10), @Time, 126)+' 16:30:00.000' AS NotificationRequestDateTime,
                         --       6 AS NotificationID
                         --FROM AD
                         --WHERE NOT EXISTS
                         --(
                         --    SELECT 1
                         --    FROM UserMaster um1
                         --    WHERE RoleID NOT IN(14)
                         --    AND um1.UserID = AD.UserId
                         --)
                         --AND CONVERT(DATE, NotificationRequestDateTime) = CONVERT(DATE, @Time)
                         --UNION ALL
                         SELECT IsSend,
                                UserID,
                                CandidateID,
                                CandidateName,
                                RequirementID,
                                RequirementCode,
                                CONVERT( VARCHAR(10), @Time, 126)+' 14:00:00.000' AS NotificationRequestDateTime,
                                5 AS NotificationID
                         FROM AD
                         --WHERE CONVERT(DATE, NotificationRequestDateTime) = CONVERT(DATE, DATEADD(DAY, 1, @Time));
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

