
CREATE PROCEDURE [Usp_SC_GetAll_ActiveSupportServicesMaster] 
-- =============================================
-- Author:		Drashti Patel
-- Create date:	26th Nov 2019
-- Description:	Get All SupportServicesMaster List for dropdown bind
-- Parameters: Exec Usp_SC_GetAll_ActiveSupportServicesMaster
-- =============================================
-- Add the parameters for the stored procedure here

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT SupportSvrID,
                    Services
             FROM SupportServicesMaster WITH (NOLOCK)
             WHERE IsActive = 1
             ORDER BY Services;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

