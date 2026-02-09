
CREATE PROCEDURE[Usp_SC_IU_DeactiveFeedbackMaster]
-- =============================================
-- Author: Drashti Patel
-- Create date	: 16th mar 2020
-- =============================================
@UserID             INT          = NULL,
@CandidateID        INT          = NULL,
@Description        VARCHAR(500) = NULL,
@UserTypeID         INT          = 0,
@DeactiveFeedbackID INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@UserID = 0)
                 BEGIN
                     SET @UserID = NULL;
                 END;
             IF(@CandidateID = 0)
                 BEGIN
                     SET @CandidateID = NULL;
                 END;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM DeactiveFeedbackMaster WITH (NOLOCK)
                   WHERE((@CandidateID IS NOT NULL
                          AND CandidateID = @CandidateID)
                         OR (@CandidateID IS NULL
                             AND 1 = 1))
                        AND ((@UserID IS NOT NULL
                              AND UserID = @UserID)
                             OR (@UserID IS NULL
                                 AND 1 = 1))
               ))
                 BEGIN
                     INSERT INTO [dbo].[DeactiveFeedbackMaster]
                     ([UserID],
                      [CandidateID],
                      [Description],
                      [CreatedDate],
                      [UserTypeID]
                     )
                     VALUES
                     (@UserID,
                      @CandidateID,
                      @Description,
                      GETDATE(),
                      @UserTypeID
                     );
                     SET @DeactiveFeedbackID = IDENT_CURRENT('DeactiveFeedbackMaster');
                     IF(@DeactiveFeedbackID > 0)
                         BEGIN
                             IF(@UserID IS NOT NULL
                                AND @UserID > 0)
                                 BEGIN
                                     UPDATE [dbo].[UserMaster]
                                       SET
                                           [ModifiedDate] = GETDATE(),
                                           [IsActive] = 0
                                     WHERE [UserID] = @UserID;
                                 END;
                             ELSE
                             IF(@CandidateID IS NOT NULL
                                AND @CandidateID > 0)
                                 BEGIN
                                     --Add unsubscribe code to candidateFlags
                                     DECLARE @Comm VARCHAR(50)= 'Profile deactivated  on '+CAST(GETDATE() AS VARCHAR(50));
                                     EXEC [usp_IU_Candidate_Flag]
                                          @CandidateID = @CandidateID,
                                          @FlagID = 8,
                                          @Comment = @Comm,
                                          @CompanyID = 0;
                                 END;
                         END;
                 END;
             SELECT @DeactiveFeedbackID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
             SELECT 0 AS UserID,
                    *
             FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 15);
         END CATCH;
     END;

GO

