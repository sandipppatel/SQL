

CREATE PROCEDURE [Beta_Usp_RTN_Delete_JobAlertMaster]
-- =============================================
-- Author: Sandip Patel
-- Create date	: 28-May-2020
-- Description	:For APP Team -> Use of activate/deactivate job alert from listing page.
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

