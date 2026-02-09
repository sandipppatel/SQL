CREATE PROCEDURE [Beta_Usp_Career_IU_SMTPMaster]
-- =============================================
-- Author : Drashti Patel
-- Create date : 3rd June 2020
-- Description : Insert/update Header SMTPMaster
-- =============================================
-- Add the parameters for the stored procedure here		
@SMTPID              INT          = 0,
@ServerName          VARCHAR(50)  = 0,
@PortNumber          INT          = 0,
@IsSSLRequired       BIT          = 0,
@HeaderTemplate      VARCHAR(MAX) = NULL,
@CreatedOrModifiedBy INT          = 0,
@IsActive            BIT          = 1
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ID INT= 0;
             IF(@SMTPID = 0)
                 BEGIN
                     IF(@ServerName <> ''
                        AND @ServerName IS NOT NULL)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT ServerName
                                   FROM SMTPMaster WITH (NOLOCK)
                                   WHERE ServerName = @ServerName
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].[SMTPMaster]
                                     ([ServerName],
                                      [PortNumber],
                                      [IsSSLRequired],
                                      [CreatedBy],
                                      [CreatedDate],
                                      [IsActive]
                                     )
                                     VALUES
                                     (@ServerName,
                                      @PortNumber,
                                      @IsSSLRequired,
                                      @CreatedOrModifiedBy,
                                      GETDATE(),
                                      @IsActive
                                     );
                                     SET @ID = IDENT_CURRENT('SMTPMaster');
                                 END;
                         END;
                 END;
             ELSE
             IF(@SMTPID > 0
                AND @SMTPID IS NOT NULL
                AND (NOT EXISTS
                    (
                        SELECT ServerName
                        FROM SMTPMaster WITH (NOLOCK)
                        WHERE ServerName = @ServerName
                              AND SMTPID <> @SMTPID
                    )))
                 BEGIN
                     UPDATE [dbo].[SMTPMaster]
                       SET
                           [ServerName] = @ServerName,
                           [PortNumber] = @PortNumber,
                           [IsSSLRequired] = @IsSSLRequired,
                           [ModifiedBy] = @CreatedOrModifiedBy,
                           [ModifiedDate] = GETDATE(),
                           [IsActive] = @IsActive
                     WHERE SMTPID = @SMTPID;
                     SET @ID = @SMTPID;
                 END;
             SELECT @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

