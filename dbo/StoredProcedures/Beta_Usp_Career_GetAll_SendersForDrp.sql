CREATE PROCEDURE [Beta_Usp_Career_GetAll_SendersForDrp]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 11st June 2020
-- Description	: Get All Record of dbo.SenderMaster for drp
--Parameters	: Exec [Beta_Usp_Career_GetAll_SendersForDrp] 
-- =============================================

@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @IsIncludeActiveOnly BIT= 1, @SenderID INT= 0;
             IF(@CampaignID > 0)
                 BEGIN
                     SELECT @SenderID = SenderID
                     FROM CampaignMaster WITH (NOLOCK)
                     WHERE CampaignID = @CampaignID;
                     IF(@SenderID > 0)
                         BEGIN
                             SELECT @IsIncludeActiveOnly = IsActive
                             FROM SenderMaster WITH (NOLOCK)
                             WHERE SenderID = @SenderID;
                         END;
                 END;
             SELECT SenderID,
                    SenderName
             FROM SenderMaster WITH (NOLOCK)
             WHERE((@IsIncludeActiveOnly = 1
                    AND IsActive = 1)
                   OR (@IsIncludeActiveOnly = 0
                       AND 1 = 1))
					   AND IsConfirmed = 1
             ORDER BY SenderName ASC;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

