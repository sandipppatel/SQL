CREATE PROCEDURE [Beta_Usp_Career_Get_ContactProjectMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 16th July 2020
-- Description : Select ContactProjectMaster
--EXEC [Beta_Usp_Career_Get_ContactProjectMaster] '1,3,2'
-- =============================================
-- Add the parameters for the stored procedure here	
@ContactProjectMasterID INT = 0--VARCHAR(100) = ''
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             SELECT ContactProjectMasterID,
                    ProjectName,
                    IsIncludeSubClient,
                    ConnectionString AS ProjectConnectionString,
                    CreatedDate,
                    IsActive
             FROM ContactProjectMaster WITH (NOLOCK)
             WHERE ContactProjectMasterID = @ContactProjectMasterID --AND
			  --((@ContactProjectMasterID IS NOT NULL
                            --AND @ContactProjectMasterID <> '')
                           --AND CHARINDEX(','+CAST(ContactProjectMasterID AS VARCHAR(20))+',', REPLACE(','+@ContactProjectMasterID+',', ',,', '')) > 0);
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

