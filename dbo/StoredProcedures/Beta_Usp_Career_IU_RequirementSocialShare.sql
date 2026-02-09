
CREATE PROCEDURE [Beta_Usp_Career_IU_RequirementSocialShare]
--================================================
--	Author		: Drashti Patel
--	Created On	: 22nd March 2019
--	Description	: [Beta_Usp_Career_IU_RequirementSocialShare]
--	Parameters	: EXEC Beta_Usp_Career_IU_RequirementSocialShare		
--================================================
@RequirementSocialShareID INT         = 0,
@RequirementID            INT         = 0,
@CandidateID              INT         = NULL,
@IsRegister               BIT         = 0,
@ShareWith                VARCHAR(20) = NULL,
@TypeOfCampaign           VARCHAR(20) = NULL,
@ShareDate                DATETIME    = NULL
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT;
             IF(@RequirementID IS NOT NULL
                AND @RequirementID <> '')
                 BEGIN
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM RequirementSocialShare WITH (NOLOCK)
                         WHERE RequirementSocialShareID = @RequirementSocialShareID
                     )
                         BEGIN
                             INSERT INTO [dbo].[RequirementSocialShare]
                             ([RequirementID],
                              [CandidateID],
                              [IsRegister],
                              [ShareWith],
                              [TypeOfCampaign],
                              [ShareDate]
                             )
                             VALUES
                             (@RequirementID,
                              @CandidateID,
                              @IsRegister,
                              @ShareWith,
                              @TypeOfCampaign,
                              @ShareDate
                             );
                             SET @ID = IDENT_CURRENT('RequirementSocialShare');
                             SET @RequirementSocialShareID = @ID;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].RequirementSocialShare
                               SET
                                   [RequirementID] = @RequirementID,
                                   CandidateID = @CandidateID,
                                   IsRegister = @IsRegister,
                                   ShareWith = @ShareWith,
                                   TypeOfCampaign = @TypeOfCampaign,
                                   ShareDate = @ShareDate
                             WHERE RequirementSocialShareID = @RequirementSocialShareID;
                             SET @ID = @RequirementSocialShareID;
                         END;
                 END;
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0;
         END CATCH;
     END;

GO

