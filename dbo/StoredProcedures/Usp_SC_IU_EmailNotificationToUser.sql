CREATE PROCEDURE [Usp_SC_IU_EmailNotificationToUser]
-- =============================================
-- Author:		Sunil Patel.
-- Create date: 18th April 2022
-- Description	: Insert EmailNotificationToUser generate INTERNAL NOTIFICATION EMAIL
-- 	Parameters	: Exec [usp_IU_EmailNotificationToUser] 
-- =============================================
-- Add the parameters for the stored procedure here

@EmailTo         VARCHAR(1000) = NULL,
@EmailBCC        VARCHAR(1000) = NULL,
@EmailCC         VARCHAR(1000) = NULL,
@EmailSubject    VARCHAR(1000) = NULL,
@EmailBody       VARCHAR(MAX)  = NULL,
@FromEmailID     INT           = NULL,
@SenderUserID    INT           = NULL,
@CompanyID       INT           = NULL,
@EmailSentTypeID INT           = NULL,
@CandidateID     INT           = NULL,
@RequirementID   INT           = NULL,
@ID              INT OUTPUT
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;
             --DECLARE @ID INT=0
             IF @CompanyID IS NULL
                OR @CompanyID = 0
                 BEGIN
                     SELECT @CompanyID = CompanyID
                     FROM UserMaster
                     WHERE UserEmail = @EmailTo;
                 END;
             IF @CandidateID = 0
                 BEGIN
                     SET @CandidateID = NULL;
                 END;
			 IF @EmailSentTypeID = 0
			 BEGIN
				SET @EmailSentTypeID = NULL
			 END
             INSERT INTO [dbo].[EmailNotificationToUser]
             (EmailTo,
              EmailBCC,
              EmailCC,
              EmailSubject,
              EmailBody,
              SentDate,
              FromEmailID,
              SenderUserID,
              IsMailSent,
              CompanyID,
              EmailSentTypeID,
              CandidateID
             )
             VALUES
             (@EmailTo,
              --NULL,
              --NULL,
              --This is because our email system was down and that's why chirayu@rangam.com email is not working.
              @EmailBCC,
              @EmailCC,
              @EmailSubject,
              @EmailBody,
              GETDATE(),
              @FromEmailID,
              @SenderUserID,
              0,
              @CompanyID,
              @EmailSentTypeID,
              @CandidateID
             );
             SET @ID = IDENT_CURRENT('EmailNotificationToUser');
             IF @RequirementID IS NOT NULL
                AND @RequirementID > 0
                 BEGIN
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM RequirementEmailNotificationToHMLogTxn WITH (NOLOCK)
                         WHERE RequirementID = @RequirementID
                     )
                         BEGIN
                             INSERT INTO RequirementEmailNotificationToHMLogTxn(EmailNotificationToUserID,RequirementID)
                             VALUES
                             (@ID,
                              @RequirementID
                             );
                         END;
                 END;
             return @ID;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

