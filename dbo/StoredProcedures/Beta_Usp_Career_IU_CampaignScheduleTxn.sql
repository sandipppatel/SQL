CREATE PROCEDURE [Beta_Usp_Career_IU_CampaignScheduleTxn]
-- =============================================
-- Author : Drashti Patel
-- Create date : 17th June 2020
-- Description : Insert/update CampaignScheduleTxn
-- =============================================
-- Add the parameters for the stored procedure here		
@CampaignScheduleID  INT          = 0,
@CampaignID          INT          = 0,
@ScheduleDateTime    DATETIME     = NULL,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1,
@TimeZone            VARCHAR(100) = NULL
--@IsScheduled		 BIT		  = 0,
--@IsProcessed         INT          = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@CampaignScheduleID = 0)
                 BEGIN
                     IF(@ScheduleDateTime <> ''
                        AND @ScheduleDateTime IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT CampaignID
                                   FROM CampaignScheduleTxn WITH (NOLOCK)
                                   WHERE CampaignID = @CampaignID
                                         AND IsActive = 1
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[CampaignScheduleTxn]
                                     ([CampaignID],
                                      [ScheduleDateTime],
                                      [CreatedDate],
                                      [CreatedBy],
                                      [IsActive],
                                      [TimeZone]
									  --[IsScheduled],
									  --[IsProcessed]
                                     )
                                     VALUES
                                     (@CampaignID,
                                      @ScheduleDateTime,
                                      GETDATE(),
                                      @CreatedOrModifiedBy,
                                      @IsActive,
                                      @TimeZone
									  --@IsScheduled,
									  --@IsProcessed
                                     );
                                     SET @ID = IDENT_CURRENT('CampaignScheduleTxn');
                                 END;
                         END;
                 END;
             ELSE
             IF(@CampaignScheduleID > 0)
                 BEGIN
                     UPDATE [dbo].[CampaignScheduleTxn]
                       SET
                           [ScheduleDateTime] = @ScheduleDateTime,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive,
					  [TimeZone] = @TimeZone
                     WHERE CampaignScheduleID = @CampaignScheduleID;
                     SET @ID = @CampaignScheduleID;
                 END;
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
                     (@CampaignID,
                      CASE
                          WHEN @IsActive = 1
                          THEN 2
                          WHEN @IsActive = 0
                          THEN 1
                      END,
                      @CreatedOrModifiedBy,
                      GETDATE()
                     );
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

