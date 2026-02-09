CREATE PROCEDURE [dbo].[Beta_usp_IU_SendRateUpdateEmailNotification]                  
-- ===============================================                              
-- Author  : Srishti Gaur                              
-- Create date : 23-Jan-2025                              
-- Description : CABID:10796                              
-- ================================================               
    @SelectionId INT  ,                  
    @UserID INT ,                  
    @SenderUserIDs VARCHAR(255) ,                  
    @BillRateFromClient DECIMAL(9,2),                  
    @PayRateToCandidate DECIMAL(9,2),                  
    @IsDirectorValidation BIT ,                  
 @feedback VARCHAR(MAX),                  
 @SubmissionStatus INT                   
AS                  
BEGIN                  
 BEGIN TRY                  
 DECLARE @EmailNotificationToUserId INT ,              
 @ActionDateTime DateTime,@UID INT;              
              
  WITH EmailInfo AS (            
    SELECT TOP 1            
        EmailToCandidateID,            
        EmailSentDate,
		UserID
    FROM EmailToCandidate WITH (NOLOCK)            
    WHERE RequirementID = (            
        SELECT RequirementID            
        FROM Selection WITH (NOLOCK)            
        WHERE SelectionID = @SelectionId            
    )            
    AND EmailSubject LIKE '%Approval Required for Exception Rate Validation at%'            
)            
SELECT             
    @EmailNotificationToUserId = EmailToCandidateID,            
    @ActionDateTime = EmailSentDate,
	@UID = UserID
FROM EmailInfo;            
            
    BEGIN                  
        INSERT INTO SendRateUpdateEmailNotificationTxn                  
            (SelectionId, ActionDateTime, EmailNotificationToUserId, SenderID, ReceiverID, BillRateFromClient, PayRateToCandidate, IsDirectorValidation , CommentByDirector , SubmissionStatus , LastModifiedon , IsDSDValidation)                  
        VALUES                  
            (@SelectionId, @ActionDateTime, @EmailNotificationToUserId , @UID, @SenderUserIDs, @BillRateFromClient, @PayRateToCandidate, @IsDirectorValidation , @feedback , @SubmissionStatus , GETDATE() , 1);                  
                  
    END                  
 Select @EmailNotificationToUserId;                  
 END TRY                   
 BEGIN CATCH                            
        -- Error handling procedure                            
        EXEC uspErrorHandling;                            
    END CATCH                      
END

GO

