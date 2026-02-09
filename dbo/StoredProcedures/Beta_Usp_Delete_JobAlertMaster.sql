CREATE PROCEDURE [Beta_Usp_Delete_JobAlertMaster]
-- =============================================
-- Author: Apeksha Patel
-- Create date	: 28-April-2020
-- Description	:use of activate/deactivate job alert from listing page.
-- Execution    : Exec [Beta_Usp_Delete_JobAlertMaster]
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
                           IsAlertActive = @IsAlertActive,
                           ModifiedDate = GETDATE()
                     WHERE JobAlertMasterID = @JobAlertMasterID;
                 END;
             SELECT @JobAlertMasterID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

