CREATE PROCEDURE [Usp_EmailMarketing_GetALL_ActionMaster]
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
             SELECT ActionID AS Value,
                    ActionName AS [Text]
             FROM ActionMaster WITH (NOLOCK)
             WHERE ActionID IN(3, 7)
             ORDER BY ActionName;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

