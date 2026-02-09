
CREATE PROCEDURE [Beta_Usp_Career_IU_FooterTemplateMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 29th May 2020
-- Description : Insert/update Footer Template Master
-- =============================================
-- Add the parameters for the stored procedure here		
@FooterTemplateID    INT          = 0,
@FooterTemplateName  VARCHAR(200) = 0,
@FooterTemplate      VARCHAR(MAX) = NULL,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@FooterTemplateID = 0)
                 BEGIN
                     IF(@FooterTemplateName <> ''
                        AND @FooterTemplateName IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT FooterTemplateName
                                   FROM FooterTemplateMaster WITH (NOLOCK)
                                   WHERE FooterTemplateName = @FooterTemplateName
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[FooterTemplateMaster]
                                     ([FooterTemplateName],
                                      [FooterTemplate],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [IsActive]
                                     )
                                     VALUES
                                     (@FooterTemplateName,
                                      @FooterTemplate,
                                      @CreatedOrModifiedBy,
                                      GETDATE(),
                                      @IsActive
                                     );
                                     SET @ID = IDENT_CURRENT('FooterTemplateMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@FooterTemplateID > 0
                AND @FooterTemplateID IS NOT NULL
                AND (NOT EXISTS
                    (
                        SELECT FooterTemplateName
                        FROM FooterTemplateMaster  WITH (NOLOCK)
                        WHERE FooterTemplateName = @FooterTemplateName
                              AND FooterTemplateID <> @FooterTemplateID
                    )))
                 BEGIN
                     UPDATE [dbo].[FooterTemplateMaster]
                       SET
                           [FooterTemplateName] = @FooterTemplateName,
                           [FooterTemplate] = @FooterTemplate,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive
                     WHERE FooterTemplateID = @FooterTemplateID;
                     SET @ID = @FooterTemplateID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

