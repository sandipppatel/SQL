

CREATE PROCEDURE [dbo].[usp_IU_EmailToCandidateReadFlag]
-- =============================================
-- Author		: HARESH
-- Create date	: 24-12-2015
-- Description	: usp_IU_EmailToCandidateReadFlag
-- Change Desc : Task ID : 1462 
-- =============================================
@EmailToCandidateTxnID INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             IF @EmailToCandidateTxnID <> 0
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM EmailToCandidateTxn WITH (NOLOCK)
                         WHERE EmailToCandidateTxnID = @EmailToCandidateTxnID
                     )
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT EmailToCandidateTxnID
                                 FROM EmailToCandidateReadFlag WITH (NOLOCK)
                                 WHERE EmailToCandidateTxnID = @EmailToCandidateTxnID
                             )
                                 BEGIN
                                     INSERT INTO EmailToCandidateReadFlag
                                     (EmailToCandidateTxnID,
                                      EmailReadDate
                                     )
                                     VALUES
                                     (@EmailToCandidateTxnID,
                                      GETDATE()
                                     );
                                     DECLARE @CID INT= 0;
                                     SET @CID =
                                     (
                                         SELECT TOP 1 CandidateID
                                         FROM EmailToCandidateTxn ECT WITH (NOLOCK)
                                              INNER JOIN EmailToCandidateReadFlag ERF WITH (NOLOCK) ON ERF.EmailToCandidateTxnID = ECT.EmailToCandidateTxnID
                                         WHERE ECT.EmailToCandidateTxnID = @EmailToCandidateTxnID
                                     );
                                     UPDATE CandidateMaster
                                       SET
                                           VerifiedByEmail = 1
                                     WHERE CandidateID = @CID;
                                     DECLARE @EmailSendTypeID INT= 0;
                                     SELECT @EmailSendTypeID = ee.EmailSentTypeID
                                     FROM EmailToCandidate ee WITH (nolock)
                                          INNER JOIN EmailToCandidateTxn etxn WITH (nolock) ON ee.EmailToCandidateID = etxn.EmailToCandidateID
                                     WHERE etxn.EmailToCandidateTxnID = @EmailToCandidateTxnID;
                                     IF @EmailSendTypeID = 2
                                         BEGIN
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
                                                    SELECT DISTINCT
                                                           0 IsSend,
                                                           XX.UserId,
                                                           ECT.CandidateID,
                                                           CONCAT(CM.FirstName, ' ', CM.LastName),
                                                           RM.RequirementID,
                                                           RM.RequirementCode,
                                                           GETDATE(),
                                                           13
                                                    FROM EmailToCandidate EC WITH (NOLOCK)
                                                         INNER JOIN EmailToCandidateTxn ECT WITH (NOLOCK) ON EC.EmailToCandidateID = ECT.EmailToCandidateID
                                                         INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = ECT.CandidateID
                                                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = EC.RequirementID
                                                         INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                                         --INNER JOIN RequirementPriorityStartDate prioritys WITH (NOLOCK) ON prioritys.RequirementID = rm.RequirementID AND prioritys.IsPriority = 1
                                                         LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID
                                                                                                             AND IsRequirementAssignedActive = 1
                                                         CROSS APPLY
                                                    (
                                                        SELECT UT.TokenID,
                                                               UT.UserId
                                                        FROM UserTokenTxn UT WITH (NOLOCK)
                                                             INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
                                                                                                       AND um.IsActive = 1
                                                                                                       AND (RUT.TeamLead = UM.UserID
                                                                                                            OR RAT.UserID = UM.UserID
                                                                                                            OR RUT.AccountManager = UM.UserID)
                                                    ) xx
                                                    WHERE ECT.EmailToCandidateTxnID = @EmailToCandidateTxnID
                                                          AND NOT EXISTS
                                                    (
                                                        SELECT 1
                                                        FROM CloudNotification CN
                                                        WHERE CM.CandidateID = CN.CandidateID
                                                              AND RM.RequirementID = cn.RequirementID
                                                              AND CN.UserID = xx.UserId
                                                    );
                                         END;
                                 END;
                         END;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

