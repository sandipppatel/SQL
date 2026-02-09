CREATE PROCEDURE [Beta_Usp_Career_GetAll_ContactProjectMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 15th July 2020
-- Description	: Get All Record of dbo.ContactListMaster for drp
--Parameters	: Exec [Beta_Usp_Career_GetAll_ContactProjectMaster]
-- =============================================
--@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT ContactProjectMasterID,
                    ProjectName,
                    IsActive
             FROM ContactProjectMaster WITH (NOLOCK)
             WHERE IsActive = 1
             ORDER BY ProjectName ASC;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

