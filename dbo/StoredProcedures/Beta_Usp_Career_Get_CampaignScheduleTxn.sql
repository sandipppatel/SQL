CREATE PROCEDURE [Beta_Usp_Career_Get_CampaignScheduleTxn]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 17th June 2020
-- Description	: Get Record of dbo.CampaignScheduleTxn
--Parameters	: Exec [Beta_Usp_Career_Get_CampaignScheduleTxn] 
-- =============================================
@CampaignID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT CampaignScheduleID,
                    CampaignID,
                    ScheduleDateTime,
                    IsActive,
				TimeZone
             FROM CampaignScheduleTxn WITH (NOLOCK)
             WHERE CampaignID = @CampaignID
                   AND IsActive = 1;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

