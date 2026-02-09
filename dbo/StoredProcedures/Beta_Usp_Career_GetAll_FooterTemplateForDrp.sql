CREATE PROCEDURE [Beta_Usp_Career_GetAll_FooterTemplateForDrp]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11st June 2020
-- Description	: Get All Record of dbo.FooterTemplateMaster for drp
--Parameters	: Exec [Beta_Usp_Career_GetAll_FooterTemplateForDrp] 
-- =============================================

@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @IsIncludeActiveOnly BIT= 1, @FooterTemplateID INT= 0;
             IF(@CampaignID > 0)
                 BEGIN
                     SELECT @FooterTemplateID = FooterTemplateID
                     FROM CampaignMaster WITH (NOLOCK)
                     WHERE CampaignID = @CampaignID;
                     IF(@FooterTemplateID > 0)
                         BEGIN
                             SELECT @IsIncludeActiveOnly = IsActive
                             FROM FooterTemplateMaster WITH (NOLOCK)
                             WHERE FooterTemplateID = @FooterTemplateID;
                         END;
                 END;
             SELECT FooterTemplateID,
                    FooterTemplateName
             FROM FooterTemplateMaster WITH (NOLOCK)
             WHERE((@IsIncludeActiveOnly = 1
                    AND IsActive = 1)
                   OR (@IsIncludeActiveOnly = 0
                       AND 1 = 1))
             ORDER BY FooterTemplateName ASC;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

