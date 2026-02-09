CREATE PROCEDURE [Beta_Usp_Career_IsExists_CampaignName] 

/*
Author		:	Drashti Patel
Created ON.	:	11th  June 2020
Description :	check whether Footer template Name exist at CampaignMaster
Parameter	:	EXEC[Beta_Usp_Career_IsExists_CampaignName] 1,'Test tempate1'
*/

@CampaignID   INT          = 0,
@CampaignName VARCHAR(200) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@CampaignName <> ''
                AND @CampaignName IS NOT NULL)
                 BEGIN
                     SELECT ISNULL(
                                  (
                                      SELECT CampaignID
                                      FROM CampaignMaster CM WITH (NOLOCK)
                                      WHERE CampaignName = @CampaignName
                                            AND ((@CampaignID <> 0
                                                  AND CampaignID <> @CampaignID)
                                                 OR (@CampaignID = 0
                                                     AND 1 = 1))
                                  ), 0);
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

