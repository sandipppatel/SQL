CREATE PROCEDURE [Beta_Usp_Career_IU_CampaignUnsubscribe]
-- =============================================
-- Author : Drashti Patel
-- Create date : 17th June 2020
-- Description : Insert/update CampaignUnsubscribe
-- =============================================
-- Add the parameters for the stored procedure here		
@CampaignID INT = 0,
@ContactID  INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@CampaignID <> 0
                AND @ContactID <> 0)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT CampaignUnsubscribeID
                           FROM CampaignUnsubscribe WITH (NOLOCK)
                           WHERE CampaignID = @CampaignID
                                 AND ContactID = @ContactID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[CampaignUnsubscribe]
                             ([CampaignID],
                              [ContactID],
                              [CreatedDate]
                             )
                             VALUES
                             (@CampaignID,
                              @ContactID,
                              GETDATE()
                             );
                             SET @ID = IDENT_CURRENT('ContactListMaster');
                         END;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

