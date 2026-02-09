CREATE PROCEDURE [Beta_Usp_Career_IU_SenderMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 4th June 2020
-- Description : Insert/update Header SenderMaster
-- =============================================
-- Add the parameters for the stored procedure here
@SenderID            INT          = 0,
@SMTPID              INT          = 0,
@SenderName          VARCHAR(100) = '',
@SenderEmail         VARCHAR(255) = '',
@Password            VARCHAR(200) = '',
@IsConfirmed         BIT          = 0,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@SenderID = 0)
                 BEGIN
                     IF(@SenderEmail <> ''
                        AND @SenderEmail IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT SenderEmail
                                   FROM SenderMaster WITH (NOLOCK)
                                   WHERE SenderEmail = @SenderEmail
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[SenderMaster]
                                     ([SMTPID],
                                      [SenderName],
                                      [SenderEmail],
                                      [Password],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [IsActive],
                                      [IsConfirmed]
                                     )
                                     VALUES
                                     (@SMTPID,
                                      @SenderName,
                                      @SenderEmail,
                                      @Password,
                                      @CreatedOrModifiedBy,
                                      GETDATE(),
                                      @IsActive,
                                      0
                                     );
                                     SET @ID = IDENT_CURRENT('SenderMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@SenderID > 0
                AND @SenderID IS NOT NULL
                AND (NOT EXISTS
                    (
                        SELECT SenderEmail
                        FROM SenderMaster WITH (NOLOCK)
                        WHERE SenderEmail = @SenderEmail
                              AND SenderID <> @SenderID
                    )))
                 BEGIN
                     UPDATE [dbo].[SenderMaster]
                       SET
                           [SMTPID] = @SMTPID,
                           [SenderName] = @SenderName,
                           [SenderEmail] = @SenderEmail,
                           [Password] = @Password,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive,
                           [IsConfirmed] = @IsConfirmed
                     WHERE SenderID = @SenderID;
                     SET @ID = @SenderID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

