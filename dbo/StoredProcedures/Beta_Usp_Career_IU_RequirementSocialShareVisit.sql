

CREATE PROCEDURE [dbo].[Beta_Usp_Career_IU_RequirementSocialShareVisit]
--================================================
--	Author		: DRASHTI PATEL
--	Created On	: 20th March 2019
--	Description	: [Beta_Usp_Career_IU_RequirementSocialShareVisit]
--	Parameters	: EXEC Beta_Usp_Career_IU_RequirementSocialShareVisit 			
--================================================
@RequirementID  INT         = 0,
@ShareWith      VARCHAR(20) = NULL,
@TypeOfCampaign VARCHAR(20) = NULL,
@ShareDate      DATETIME    = NULL
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT = 0;
             IF(@RequirementID IS NOT NULL
                AND @RequirementID <> '')
                 BEGIN
                     INSERT INTO [dbo].[RequirementSocialShareVisit]
                     ([RequirementID],
                      [ShareWith],
                      [TypeOfCampaign],
                      [ShareDate],
                      [VisitDate]
                     )
                     VALUES
                     (@RequirementID,
                      @ShareWith,
                      @TypeOfCampaign,
                      @ShareDate,
                      GETDATE()
                     );
                     SET @ID = IDENT_CURRENT('EmailToCandidate');
                 END;
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

