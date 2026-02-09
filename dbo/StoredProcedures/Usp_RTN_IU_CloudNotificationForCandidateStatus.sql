
CREATE PROCEDURE [Usp_RTN_IU_CloudNotificationForCandidateStatus]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 19/01/2018
--	Description	: When candidate status changed then notification is fired.

/*  Select * from RTNCloudNotification Where NotificationID in (10)
	Parameters : EXEC [dbo].[Usp_RTN_IU_CloudNotificationForCandidateStatus]
*/

@SelectionID INT = 0,
@ActionID    INT = 0 
--=============================================
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @Time DATETIME= GETDATE();
		     IF @ActionID = 1
                 BEGIN
                     WITH AD
                          AS(SELECT DISTINCT
                                    0 AS IsSend,
                                    S.CandidateID,
                                    --isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                                    rm.RequirementID,
                                    --rm.RequirementCode,
                                    CONVERT( DATE, ms.ActionTakenDate) AS NotificationRequestDateTime,
                                    ss.ActionID,
                                    NULL NotificationID
                             FROM MultipleSelection MS WITH (NOLOCK)
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
						    INNER JOIN CandidateTokenTxn CT WITH(NOLOCK) ON CT.CandidateID = S.CandidateID
                             WHERE SS.SelectionID = @SelectionID
                                   AND MS.ActionTaken = 1 AND SS.ActionID = 1
							AND EXISTS(SELECT 1 FROM CandidateNotificationOnOff CN WITH(NOLOCK) WHERE CN.IsOn = 1 AND CN.CandidateID = CM.CandidateID)
							)
                          INSERT INTO [dbo].RTNCloudNotification
                          (IsSend,
                           ActionID,
                           CandidateID,
                           --CandidateName,
                           RequirementID,
                           --RequirementCode,
                           NotificationRequestDateTime,
                           NotificationID
                          )
                                 SELECT IsSend,
                                        ActionID,
                                        CandidateID,
                                        --CandidateName,
                                        RequirementID,
                                        --RequirementCode,
                                        @Time AS NotificationRequestDateTime,
                                        null AS NotificationID
                                 FROM AD;
                 END;
             ELSE 
             IF @ActionID = 3
                 BEGIN
                     WITH AD
                          AS(SELECT DISTINCT
                                    0 AS IsSend,
                                    S.CandidateID,
                                    --isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                                    rm.RequirementID,
                                    --rm.RequirementCode,
                                    CONVERT( DATE, ms.ActionTakenDate) AS NotificationRequestDateTime,
                                    ss.ActionID,
                                    NULL NotificationID
                             FROM MultipleSelection MS WITH (NOLOCK)
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                  INNER JOIN SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID = MS.MultipleSelectionID
                                  INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
						    INNER JOIN CandidateTokenTxn CT WITH(NOLOCK) ON CT.CandidateID = S.CandidateID
                             WHERE SS.SelectionID = @SelectionID
                                   AND SM.SubmissionStatus = 2
                                   AND MS.ActionTaken = 3
							AND EXISTS(SELECT 1 FROM CandidateNotificationOnOff CN WITH(NOLOCK) WHERE CN.IsOn = 1 AND CN.CandidateID = CM.CandidateID))
                          INSERT INTO [dbo].RTNCloudNotification
                          (IsSend,
                           ActionID,
                           CandidateID,
                           --CandidateName,
                           RequirementID,
                           --RequirementCode,
                           NotificationRequestDateTime,
                           NotificationID
                          )
                                 SELECT IsSend,
                                        ActionID,
                                        CandidateID,
                                        --CandidateName,
                                        RequirementID,
                                        --RequirementCode,
                                        @Time AS NotificationRequestDateTime,
                                        10 AS NotificationID
                                 FROM AD;
                 END;
             ELSE 
		   IF @ActionID = 4
                 BEGIN
                     WITH AD
                          AS(SELECT DISTINCT
                                    0 AS IsSend,
                                    S.CandidateID,
                                    --isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                                    rm.RequirementID,
                                    --rm.RequirementCode,
                                    CONVERT( DATE, ms.ActionTakenDate) AS NotificationRequestDateTime,
                                    ss.ActionID,
                                    0 NotificationID
                             FROM MultipleSelection MS WITH (NOLOCK)
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
						    INNER JOIN CandidateTokenTxn CT WITH(NOLOCK) ON CT.CandidateID = S.CandidateID
                             WHERE SS.SelectionID = @SelectionID
                                   AND MS.ActionTaken = 4
							AND EXISTS(SELECT 1 FROM CandidateNotificationOnOff CN WITH(NOLOCK) WHERE CN.IsOn = 1 AND CN.CandidateID = CM.CandidateID))
                          INSERT INTO [dbo].RTNCloudNotification
                          (IsSend,
                           ActionID,
                           CandidateID,
                           --CandidateName,
                           RequirementID,
                           --RequirementCode,
                           NotificationRequestDateTime,
                           NotificationID
                          )
                                 SELECT IsSend,
                                        ActionID,
                                        CandidateID,
                                        --CandidateName,
                                        RequirementID,
                                        --RequirementCode,
                                        @Time AS NotificationRequestDateTime,
                                        NULL AS NotificationID
                                 FROM AD;
                 END;
             ELSE
             IF @ActionID = 5
                 BEGIN
                     WITH AD
                          AS(SELECT DISTINCT
                                    0 AS IsSend,
                                    S.CandidateID,
                                    --isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                                    rm.RequirementID,
                                    --rm.RequirementCode,
                                    IM.InterviewDateTime AS NotificationRequestDateTime,
							 ss.ActionID,
                                    0 NotificationID
                             FROM MultipleSelection MS WITH (NOLOCK) 
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                  LEFT JOIN InterviewTXN iTxn WITH (NOLOCK) ON iTxn.MultipleSelectionID = MS.MultipleSelectionID
						    LEFT JOIN  InterviewMaster IM WITH (NOLOCK) ON iTxn.InterviewID = IM.InterviewID
						    INNER JOIN CandidateTokenTxn CT WITH(NOLOCK) ON CT.CandidateID = S.CandidateID

                             WHERE ms.ActionTaken = 5
                                   AND IM.InterviewResultID in (1)
							AND SS.SelectionID = @SelectionID
							AND EXISTS(SELECT 1 FROM CandidateNotificationOnOff CN WITH(NOLOCK) WHERE CN.IsOn = 1 AND CN.CandidateID = CM.CandidateID)
                          )
                          INSERT INTO [dbo].RTNCloudNotification
                          (IsSend,
                           ActionID,
                           CandidateID,
                           --CandidateName,
                           RequirementID,
                           --RequirementCode,
                           NotificationRequestDateTime,
                           NotificationID
                          )
                                 SELECT IsSend,
                                        ActionID,
                                        CandidateID,
                                        --CandidateName,
                                        RequirementID,
                                        --RequirementCode,
                                        DATEADD(HOUR, -2, NotificationRequestDateTime) AS NotificationRequestDateTime,
                                        11 AS NotificationID
                                 FROM AD;
                 END;
		   ELSE
		   IF @ActionID = 7
                 BEGIN
                     WITH AD
                          AS(SELECT DISTINCT
                                    0 AS IsSend,
                                    S.CandidateID,
                                    --isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
                                    rm.RequirementID,
                                    --rm.RequirementCode,
                                    OM.OfferAcceptedStartDate AS NotificationRequestDateTime,
							 ss.ActionID,
                                    0 NotificationID
                             FROM MultipleSelection MS WITH (NOLOCK)  
                                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						    LEFT JOIN OfferAcceptedTXN OAT  WITH (NOLOCK) ON OAT.MultipleSelectionID =MS.MultipleSelectionID 
						    LEFT JOIN OfferAcceptedMaster OM  WITH (NOLOCK) ON  OM.OfferAcceptedID  =OAT.OfferAcceptedID
						    INNER JOIN CandidateTokenTxn CT WITH(NOLOCK) ON CT.CandidateID = S.CandidateID
                             WHERE ms.ActionTaken = 7
                                   AND OM.HiringStatusID = 2
							AND SS.SelectionID = @SelectionID
							AND EXISTS(SELECT 1 FROM CandidateNotificationOnOff CN WITH(NOLOCK) WHERE CN.IsOn = 1 AND CN.CandidateID = CM.CandidateID)
                          )
                          INSERT INTO [dbo].RTNCloudNotification
                          (IsSend,
                           ActionID,
                           CandidateID,
                           --CandidateName,
                           RequirementID,
                           --RequirementCode,
                           NotificationRequestDateTime,
                           NotificationID
                          )
                                 SELECT IsSend,
                                        ActionID,
                                        CandidateID,
                                        --CandidateName,
                                        RequirementID,
                                        --RequirementCode,
                                        NotificationRequestDateTime,
                                        NULL AS NotificationID
                                 FROM AD;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

