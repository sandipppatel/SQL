CREATE PROCEDURE [Beta_Usp_Career_IU_HeaderTemplateMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 29th May 2020
-- Description : Insert/update Header Template Master
-- =============================================
-- Add the parameters for the stored procedure here		
@HeaderTemplateID    INT          = 0,
@HeaderTemplateName  VARCHAR(200) = 0,
@HeaderTemplate      VARCHAR(MAX) = NULL,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@HeaderTemplateID = 0)
                 BEGIN
                     IF(@HeaderTemplateName <> ''
                        AND @HeaderTemplateName IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT HeaderTemplateName
                                   FROM HeaderTemplateMaster WITH (NOLOCK)
                                   WHERE HeaderTemplateName = @HeaderTemplateName
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[HeaderTemplateMaster]
                                     ([HeaderTemplateName],
                                      [HeaderTemplate],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [IsActive]
                                     )
                                     VALUES
                                     (@HeaderTemplateName,
                                      @HeaderTemplate,
                                      @CreatedOrModifiedBy,
                                      GETDATE(),
                                      @IsActive
                                     );
                                     SET @ID = IDENT_CURRENT('HeaderTemplateMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@HeaderTemplateID > 0
                AND @HeaderTemplateID IS NOT NULL
                AND (NOT EXISTS
                    (
                        SELECT HeaderTemplateName
                        FROM HeaderTemplateMaster WITH (NOLOCK)
                        WHERE HeaderTemplateName = @HeaderTemplateName
                              AND HeaderTemplateID <> @HeaderTemplateID
                    )))
                 BEGIN
                     UPDATE [dbo].[HeaderTemplateMaster]
                       SET
                           [HeaderTemplateName] = @HeaderTemplateName,
                           [HeaderTemplate] = @HeaderTemplate,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive
                     WHERE HeaderTemplateID = @HeaderTemplateID;
                     SET @ID = @HeaderTemplateID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

