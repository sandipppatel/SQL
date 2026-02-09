

CREATE PROCEDURE [Usp_IU_Job_CloudNotificationForZeroSubmissionRequirement]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 28/11/2017
--	Description	: Zero Submission on last 24 hrs requirement list for notification to consern person. It is used for job  
/*	Select * from CloudNotification  Where NotificationID in (7)
	Parameters	: EXEC  [dbo].[Usp_IU_Job_CloudNotificationForZeroSubmissionRequirement]
*/
--=============================================
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= GETDATE();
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
                    SELECT DISTINCT 0 AS IsSend,
                           XX.UserId,
                           NULL AS CandidateID,
                           NULL AS CandidateName,
                           RM.RequirementID,
                           RM.RequirementCode,
                           @Time AS NotificationRequestDateTime,
                           7 AS NotificationID
                    FROM RequirementMaster RM WITH (NOLOCK)
                         INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                         INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                         LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID and IsRequirementAssignedActive = 1
                         LEFT JOIN
					   (
						  SELECT requirementID,
							    COUNT(0) AS cnt
						  FROM Selection S
							  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
							  LEFT JOIN SubmissionTXN ST WITH (NOLOCK) ON ST.MultipleSelectionID = Ms.MultipleSelectionID
							  LEFT JOIN SubmissionMaster SM ON SM.SubmissionID = St.SubmissionID
						  WHERE ms.ActionTaken = 3
							   AND SM.SubmissionStatus = 2
						  GROUP BY RequirementID
					   ) AS S ON s.RequirementID = rm.RequirementID
                         CROSS APPLY
					   (
						  SELECT UT.TokenID,
							    UT.UserId
						  FROM UserTokenTxn UT WITH (NOLOCK)
							  INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
															    AND um.IsActive = 1
															    AND (RUT.TeamLead = UM.UserID
																	   OR 
																	   RUT.AccountManager = UM.UserID
																	   OR 
																	   RAT.UserID = UM.UserID)
					   ) xx
                    WHERE S.RequirementID IS NULL
                          AND rst.StatusID = 1 -- default OPEN status of req.
                          AND CONVERT(DATETIME, rm.CreatedDate) >= CONVERT(DATETIME, DATEADD(DD, -1, @Time))
						    AND NOT EXISTS
						  (
							 SELECT 1
							 FROM CloudNotification CN
							 WHERE CN.RequirementID = RM.RequirementID and cn.UserID  = xx.UserId and IsSend = 0 and cn.NotificationID = 7
						  )
                    ORDER BY RM.RequirementID DESC
				;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

