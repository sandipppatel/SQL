CREATE PROCEDURE [Beta_Service_EmailReceiveCount]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 11/01/2020
-- =============================================			

AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            select 1 as Success
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

