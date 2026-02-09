CREATE PROCEDURE [Beta_Usp_Career_IU_CampaignMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 11th JUNE 2020
-- Description : Insert/update Footer Campaign Master
-- =============================================
-- Add the parameters for the stored procedure here
@CampaignID               INT          = 0,
@CampaignName             VARCHAR(200) = NULL,
@CampaignSubject          VARCHAR(300) = NULL,
@SenderID                 INT          = 0,
@CampaignStatusID         INT          = 1,
@HeaderTemplateID         INT          = 0,
@FooterTemplateID         INT          = 0,
@IsIncludeUnsubscribeLink BIT          = 0,
@IsIncludeReaccuring      BIT          = 0,
@CreatedOrModifiedBy      INT          = 0,
@IsActive                 BIT          = 1,
@CampaignBody             VARCHAR(MAX) = NULL,
@UpdateBodyOnly           BIT          = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@CampaignID = 0)
                 BEGIN
                     IF(@CampaignName <> ''
                        AND @CampaignName IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT CampaignName
                                   FROM CampaignMaster WITH (NOLOCK)
                                   WHERE CampaignName = @CampaignName
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[CampaignMaster]
                                     ([CampaignName],
                                      [CampaignSubject],
                                      [SenderID],
                                      --[CampaignStatusID],
                                      [HeaderTemplateID],
                                      [FooterTemplateID],
                                      [IsIncludeUnsubscribeLink],
                                      [IsIncludeReaccuring],
                                      --,[CampaignBody]
                                      [IsActive]
                                     )
                                     VALUES
                                     (@CampaignName,
                                      @CampaignSubject,
                                      @SenderID,
                                      --@CampaignStatusID,
                                      @HeaderTemplateID,
                                      @FooterTemplateID,
                                      @IsIncludeUnsubscribeLink,
                                      @IsIncludeReaccuring,
                                      --,<CampaignBody, varchar(max),>
                                      @IsActive
                                     );
                                     SET @ID = IDENT_CURRENT('CampaignMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@CampaignID > 0
                AND @UpdateBodyOnly = 0
                AND (NOT EXISTS
                    (
                        SELECT CampaignName
                        FROM CampaignMaster WITH(NOLOCK)
                        WHERE CampaignName = @CampaignName
                              AND CampaignID <> @CampaignID
                    )))
                 BEGIN
                     UPDATE [dbo].[CampaignMaster]
                       SET
                           [CampaignName] = @CampaignName,
                           [CampaignSubject] = @CampaignSubject,
                           [SenderID] = @SenderID,
                           --[CampaignStatusID] = @CampaignStatusID,
                           [HeaderTemplateID] = @HeaderTemplateID,
                           [FooterTemplateID] = @FooterTemplateID,
                           [IsIncludeUnsubscribeLink] = @IsIncludeUnsubscribeLink,
                           [IsIncludeReaccuring] = @IsIncludeReaccuring,
                           [IsActive] = @IsActive
                     WHERE CampaignID = @CampaignID;
                     SET @ID = @CampaignID;
                 END;
             ELSE
             IF(@CampaignID > 0
                AND @UpdateBodyOnly = 1)
                 BEGIN
                     UPDATE [dbo].[CampaignMaster]
                       SET
                           [CampaignBody] = @CampaignBody
                     WHERE CampaignID = @CampaignID;
                     SET @ID = @CampaignID;
                 END;;
             IF(@ID > 0
                AND @CreatedOrModifiedBy > 0)
                 BEGIN
                     INSERT INTO [dbo].[CampaignActivityLog]
                     ([CampaignID],
                      [CampaignStatusID],
                      [ModifiedBy],
                      [ModifiedDate]
                     )
                     VALUES
                     (@ID,
                      @CampaignStatusID,
                      @CreatedOrModifiedBy,
                      GETDATE()
                     );
                     
/*IF(@CampaignStatusID > 0)
                         BEGIN
                             DECLARE @CSID TINYINT= 0;
                             SET @CSID = ISNULL(
                                               (
                                                   SELECT TOP (1) CampaignStatusID
                                                   FROM CampaignStatusLog WITH (NOLOCK)
                                                   WHERE CampaignID = @ID
                                                   ORDER BY ModifiedDate DESC
                                               ), 0);
                             IF(@CSID <> @CampaignStatusID)
                                 BEGIN
                                     INSERT INTO [dbo].[CampaignStatusLog]
                                     ([CampaignID],
                                      [CampaignStatusID],
                                      [ModifiedDate],
                                      [ModifiedBy]
                                     )
                                     VALUES
                                     (@ID,
                                      @CampaignStatusID,
                                      GETDATE(),
                                      @CreatedOrModifiedBy
                                     );
                                 END;
                         END;*/

                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

