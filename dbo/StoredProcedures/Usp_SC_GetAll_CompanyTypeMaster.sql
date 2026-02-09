
CREATE PROCEDURE [Usp_SC_GetAll_CompanyTypeMaster] 
-- =============================================
-- Author:		Drashti Patel
-- Create date:	26th Nov 2019
-- Description:	Get All CompanyMaster List 
-- Parameters: Exec Usp_SC_GetAll_CompanyTypeMaster
-- =============================================
-- Add the parameters for the stored procedure here
@ID INT = 0
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT CompanyTypeID,
                    CompanyTypeText
             FROM CompanyTypeMaster WITH (NOLOCK)
             ORDER BY CompanyTypeText;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

