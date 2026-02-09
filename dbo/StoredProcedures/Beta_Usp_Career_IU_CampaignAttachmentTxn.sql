CREATE PROCEDURE [Beta_Usp_Career_IU_CampaignAttachmentTxn]
-- =============================================
-- Author : Drashti Patel
-- Create date : 13th July 2020
-- Description : Insert CampaignAttachmentTxn
-- =============================================
-- Add the parameters for the stored procedure here	
@CampaignID          INT            = 0,
@AttachmentName      VARCHAR(300)   = NULL,
@AttachedDocument    VARBINARY(MAX) = NULL,
@AttachmentExtension VARCHAR(10)    = NULL,
@AttachmentType      VARCHAR(100)   = NULL,
@CreatedBy           INT            = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@CampaignID <> 0)
                 BEGIN
                     INSERT INTO [dbo].[CampaignAttachmentTxn]
                     ([CampaignID],
                      [AttachmentName],
                      [AttachedDocument],
                      [AttachmentExtension],
                      [AttachmentType],
                      [CreatedBy],
                      [CreatedDate],
                      [IsActive]
                     )
                     VALUES
                     (@CampaignID,
                      @AttachmentName,
                      @AttachedDocument,
                      @AttachmentExtension,
                      @AttachmentType,
                      @CreatedBy,
                      GETDATE(),
                      1
                     );
                     SET @ID = IDENT_CURRENT('CampaignAttachmentTxn');
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

