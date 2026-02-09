CREATE PROCEDURE [Usp_EmailMarketing_GetAll_HiringStatusMaster]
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
             SELECT HiringStatusID AS Value,
                    HiringStatusText AS [Text]
             FROM HiringStatusMaster WITH (NOLOCK)
             ORDER BY HiringStatusText;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

