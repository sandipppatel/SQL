
CREATE PROCEDURE [Usp_SC_GetAll_AssignJobsType] 
-- =============================================
-- Author:		Shailesh Desai
-- Create date:	05 March 2020
-- Description:	Get All Assign Jobs Type 
-- Parameters: Exec Usp_SC_GetAll_AssignJobsType
-- =============================================
-- Add the parameters for the stored procedure here
@ID INT =  0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT AssignJobsTypeMasterID,AssignJobsType
             FROM AssignJobsTypeMaster WITH (NOLOCK)
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

