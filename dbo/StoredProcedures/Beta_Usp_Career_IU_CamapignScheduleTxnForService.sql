CREATE PROCEDURE [Beta_Usp_Career_IU_CamapignScheduleTxnForService]
-- =============================================
-- Author : Drashti Patel
-- Create date : 17th June 2020
-- Description : Insert/update CamapignScheduleTxnForService
-- =============================================
-- Add the parameters for the stored procedure here		
--@CamapignScheduleTxnForServiceID  INT          = 0,
@CampaignID          INT          = 0,
@ScheduleDateTime    DATETIME     = NULL,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1,
@TimeZone            VARCHAR(100) = NULL,
@IsScheduled		 BIT		  = 0,
@IsProcessed         INT          = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             --IF(@CamapignScheduleTxnForServiceID = 0)
             --    BEGIN
                     IF(@ScheduleDateTime <> ''
                        AND @ScheduleDateTime IS NOT NULL AND @CampaignID <> 0)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT CampaignID
                                   FROM CamapignScheduleTxnForService WITH (NOLOCK)
                                   WHERE CampaignID = @CampaignID
                                         AND IsActive = 1
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[CamapignScheduleTxnForService]
                                     ([CampaignID],
                                      [ScheduleDateTime],
                                      [CreatedDate],
                                      [CreatedBy],
                                      [IsActive],
                                      [TimeZone],
									  [IsScheduled],
									  [IsProcessed]
                                     )
                                     VALUES
                                     (@CampaignID,
                                      @ScheduleDateTime,
                                      GETDATE(),
                                      @CreatedOrModifiedBy,
                                      @IsActive,
                                      @TimeZone,
									  @IsScheduled,
									  @IsProcessed
                                     );
                                     SET @ID = IDENT_CURRENT('CamapignScheduleTxnForService');
                                 END;
								 ELSE
									BEGIN
						  UPDATE [dbo].[CamapignScheduleTxnForService]
                       SET
                           [ScheduleDateTime] = @ScheduleDateTime,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive,
					  [TimeZone] = @TimeZone
                     WHERE CampaignID = @CampaignID AND IsActive = 1 AND IsProcessed = 0
                     SET @ID = ( SELECT TOP(1) CamapignScheduleTxnForServiceID
                                   FROM CamapignScheduleTxnForService WITH (NOLOCK)
                                   WHERE CampaignID = @CampaignID
                                         AND IsActive = @IsActive AND IsProcessed = 0);
						 END;
                         END;
						 
                 --END;
             
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

