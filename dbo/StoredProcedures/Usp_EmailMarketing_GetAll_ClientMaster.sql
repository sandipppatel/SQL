CREATE PROCEDURE [Usp_EmailMarketing_GetAll_ClientMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 16th July 2020
-- Description : Select ClientMaster for EmailMarketing Tool
-- =============================================
-- Add the parameters for the stored procedure here	
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             SELECT ClientID AS Value,--CONCAT(ClientID,'-3') AS Value,
                    ClientName AS [Text]
             FROM ClientMaster WITH (NOLOCK)
             WHERE IsActive = 1
			 ORDER BY ClientName;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

