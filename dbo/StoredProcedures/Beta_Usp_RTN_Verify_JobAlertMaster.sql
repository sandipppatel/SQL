

CREATE PROCEDURE [Beta_Usp_RTN_Verify_JobAlertMaster]
-- =============================================
-- Author: SANDIP Patel
-- Create date	: 28-MAY-2020
-- Description	: For App Team -> Verify JobAlert/ change to active.
-- Execution    : Exec [Beta_Usp_Verify_JobAlertMaster]
-- =============================================
@JobAlertMasterID INT = 0,
@IsAlertActive    BIT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@JobAlertMasterID <> 0)
                 BEGIN
                     UPDATE JobAlertMaster
                       SET
                           IsAlertActive = @IsAlertActive--1
                     --ModifiedDate = GETDATE()
                     WHERE JobAlertMasterID = @JobAlertMasterID
                           AND IsCandidateWithoutLogin = 1;
                 END;
             SELECT @JobAlertMasterID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

