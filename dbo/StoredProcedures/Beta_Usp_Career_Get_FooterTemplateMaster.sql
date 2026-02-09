
CREATE PROCEDURE [Beta_Usp_Career_Get_FooterTemplateMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 1st June 2020
-- Description	: Get Record of dbo.FooterTemplateMaster
--Parameters	: Exec [Beta_Usp_Career_Get_FooterTemplateMaster] 
-- =============================================
@FooterTemplateID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT FooterTemplateID,
                    FooterTemplateName,
                    FooterTemplate,
                    IsActive
             FROM FooterTemplateMaster WITH (NOLOCK)
             WHERE FooterTemplateID = @FooterTemplateID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

