

CREATE PROCEDURE [dbo].[Usp_SC_I_EmailSentMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/21/2022
-- Replica : Usp_SC_I_EmailSentMaster
-- Description:	Insert into email sent master for secure email module
-- =============================================
-- Add the parameters for the stored procedure here
@EmailToCandidateID        INT          = NULL,
@EmailNotificationToUserID INT          = NULL,
@SecureEmailValidity       INT          = 0,
@EmailTo                   VARCHAR(255) = NULL,
@EmailSubject              VARCHAR(500) = NULL,
@FromEmailID               VARCHAR(255) = NULL,
@IsReplied                 BIT          = 0
AS
	BEGIN
		SET NOCOUNT ON;
		BEGIN TRY
        
		DECLARE @TID INT= 0, @SecureEmailEmailBody VARCHAR(MAX)= NULL, @ValidToken NVARCHAR(1000)= '', @EID VARCHAR(1000)= NULL, @ETo VARCHAR(500)= NULL, @WIM VARCHAR(100);
             --BEGIN TRAN;
        SELECT @SecureEmailEmailBody = TemplateFile FROM TemplateMaster WITH(NOLOCK) WHERE TemplateID = @TID;
		IF(@SecureEmailEmailBody IS NOT NULL)
			BEGIN
				--SET @ValidToken = dbo.Encrypt(CAST(DATEADD(day, 1, GETDATE()) AS NVARCHAR), 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256);
				--SET @EID = dbo.Encrypt((CASE
				--		WHEN(@EmailToCandidateID IS NOT NULL
				--			 AND @EmailToCandidateID <> 0)
				--		THEN @EmailToCandidateID
				--		ELSE @EmailNotificationToUserID
				--		END), 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256);
				--SET @WIM = dbo.Encrypt((CASE
				--		WHEN(@EmailToCandidateID IS NOT NULL
				--			 AND @EmailToCandidateID <> 0)
				--		THEN 'c'
				--		WHEN(@EmailNotificationToUserID IS NOT NULL
				--			 AND @EmailNotificationToUserID <> 0)
				--		THEN 'u'
				--		END), 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256);
				--SET @ETo = dbo.Encrypt(@EmailTo, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256);

				SET @ValidToken = dbo.AESEncrypt(CAST(DATEADD(day, 1, GETDATE()) AS NVARCHAR))
				SET @EID = dbo.AESEncrypt((CASE
						WHEN(@EmailToCandidateID IS NOT NULL
							 AND @EmailToCandidateID <> 0)
						THEN @EmailToCandidateID
						ELSE @EmailNotificationToUserID
						END))
				SET @WIM = dbo.AESEncrypt((CASE
						WHEN(@EmailToCandidateID IS NOT NULL
							 AND @EmailToCandidateID <> 0)
						THEN 'c'
						WHEN(@EmailNotificationToUserID IS NOT NULL
							 AND @EmailNotificationToUserID <> 0)
						THEN 'u'
						END))
				SET @ETo = dbo.AESEncrypt(@EmailTo)
				SET @SecureEmailEmailBody = REPLACE(@SecureEmailEmailBody, '#SecureEmailViewLink#',
						(
							SELECT URLName
							FROM WebsiteURL
							WHERE URLID = 6
						)+'/SecureEmail/ValidUrl?idVal=#idVal#');
				DECLARE @X1 VARCHAR(200), @X VARCHAR(100)=(SELECT(DATEADD(day, @SecureEmailValidity, GETDATE())));
				DECLARE @XDT DATETIME = CAST(@X as datetime)
				DECLARE @TT VARCHAR(100) = FORMAT (@XDT, 'hh:mm tt') , @DT VARCHAR(100) = FORMAT (@XDT, 'MMMM dd, yyyy')
		
				SET @X1 =  @DT + ' at ' + @TT + ' (Eastern Time).'
				SET @SecureEmailEmailBody = REPLACE(@SecureEmailEmailBody, '#TimeLines#', @X1);
        
				INSERT INTO [dbo].EmailSentMaster
					 (Subject,
					  MessageBody,
					  FromEmail,
					  ToEmail,
					  IsSent,
					  DateCreated,
					  IsOpen,
					  OpenDate,
					  EmailNotificationToUserID,
					  EmailToCandidateID,
					  IsReplied,
					  SecureEmailValidity
					 )
				VALUES
					 (CASE
						  WHEN @IsReplied = 0
						  THEN @EmailSubject
						  ELSE @EmailSubject
					  END,
					  @SecureEmailEmailBody,
					  @FromEmailID,
					  @EmailTo,
					  0,
					  GETDATE(),
					  0,
					  NULL,
					  CASE
						  WHEN @EmailNotificationToUserID > 0
						  THEN @EmailNotificationToUserID
						  ELSE NULL
					  END,
					  CASE
						  WHEN @EmailToCandidateID > 0
						  THEN @EmailToCandidateID
						  ELSE NULL
					  END,
					  @IsReplied,
					  @X
					 );
				 DECLARE @ESID INT= 0;
				 SELECT @ESID = IDENT_CURRENT('EmailSentMaster');
				 UPDATE EmailSentMaster
				   SET
					  -- MessageBody = REPLACE(MessageBody, '#idVal#', dbo.Encrypt(@ESID, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256))
					   MessageBody = REPLACE(MessageBody, '#idVal#', dbo.AESEncrypt(@ESID))
				 WHERE EmailSentMasterId = @ESID;
			END
			--COMMIT TRAN;
		END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
        END CATCH;
        SET NOCOUNT OFF;
     END;

GO

