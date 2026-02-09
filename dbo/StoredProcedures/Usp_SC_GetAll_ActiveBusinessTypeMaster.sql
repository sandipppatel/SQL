
CREATE PROCEDURE [Usp_SC_GetAll_ActiveBusinessTypeMaster] 
-- =============================================
-- Author:		Drashti Patel
-- Create date:	26th Nov 2019
-- Description:	Get All BusinessTypeMaster List for dropdown bind
-- Parameters: Exec Usp_SC_GetAll_ActiveBusinessTypeMaster
-- =============================================
-- Add the parameters for the stored procedure here

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT BusinessTypeID,
                    BusinessTypeText
             FROM BusinessTypeMaster WITH (NOLOCK)
		   WHERE IsActive = 1
             ORDER BY BusinessTypeText;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
	    SET NOCOUNT OFF;
     END;

GO

