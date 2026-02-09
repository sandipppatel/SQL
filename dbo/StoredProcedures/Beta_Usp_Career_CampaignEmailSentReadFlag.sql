CREATE PROCEDURE [Beta_Usp_Career_CampaignEmailSentReadFlag]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 03/13/2020
-- Description	: Read email flag updated when candidate read the email 
-- =============================================
@CampaignEmailSentID INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
			SET NOCOUNT ON;
            IF @CampaignEmailSentID <> 0
				BEGIN
					IF EXISTS(SELECT 1 FROM CampaignEmailSentMaster WITH (NOLOCK)
                         WHERE CampaignEmailSentID = @CampaignEmailSentID AND CampaignEmailReadDate IS NULL
						  )
						BEGIN 
						   UPDATE CampaignEmailSentMaster 
						   SET CampaignEmailReadDate = GETDATE()
						   WHERE CampaignEmailSentID = @CampaignEmailSentID
                        END;
                END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

