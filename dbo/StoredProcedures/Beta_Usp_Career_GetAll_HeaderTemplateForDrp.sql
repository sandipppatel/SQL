CREATE PROCEDURE [Beta_Usp_Career_GetAll_HeaderTemplateForDrp]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11st June 2020
-- Description	: Get All Record of dbo.HeaderTemplateMaster for drp
--Parameters	: Exec [Beta_Usp_Career_GetAll_HeaderTemplateForDrp] 
-- =============================================

@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @IsIncludeActiveOnly BIT= 1, @HeaderTemplateID INT= 0;
             IF(@CampaignID > 0)
                 BEGIN
                     SELECT @HeaderTemplateID = FooterTemplateID
                     FROM CampaignMaster WITH (NOLOCK)
                     WHERE CampaignID = @CampaignID;
                     IF(@HeaderTemplateID > 0)
                         BEGIN
                             SELECT @IsIncludeActiveOnly = IsActive
                             FROM HeaderTemplateMaster WITH (NOLOCK)
                             WHERE HeaderTemplateID = @HeaderTemplateID;
                         END;
                 END;
             SELECT HeaderTemplateID,
                    HeaderTemplateName
             FROM HeaderTemplateMaster WITH (NOLOCK)
             WHERE((@IsIncludeActiveOnly = 1
                    AND IsActive = 1)
                   OR (@IsIncludeActiveOnly = 0
                       AND 1 = 1))
             ORDER BY HeaderTemplateName ASC;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

