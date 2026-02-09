CREATE PROCEDURE [Usp_EmailMarketing_GetAll_EmploymentProjectStatus]
-- =============================================
-- Author : Drashti Patel
-- Create date : 16th July 2020
-- Description : Select ClientMaster for ActionMaster
-- =============================================
-- Add the parameters for the stored procedure here	
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             SELECT EmploymentProjectStatusMasterID AS Value,
                    EmploymentProjectStatusText AS [Text]
             FROM EmploymentProjectStatusMaster WITH (NOLOCK)
             ORDER BY EmploymentProjectStatusText;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

