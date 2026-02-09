CREATE PROCEDURE [Beta_Usp_Career_Get_HeaderTemplateMaster]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 1st June 2020
-- Description	: Get Record of dbo.HeaderTemplateMaster
--Parameters	: Exec [Beta_Usp_Career_Get_HeaderTemplateMaster] 
-- =============================================
@HeaderTemplateID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT HeaderTemplateID,
                    HeaderTemplateName,
                    HeaderTemplate,
                    IsActive
             FROM HeaderTemplateMaster WITH (NOLOCK)
             WHERE HeaderTemplateID = @HeaderTemplateID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

