
CREATE PROCEDURE [Usp_SC_CaseManagement_IU_Notification]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 18 JULY 2024
-- Description : Insert EmailToCandidate generate EMAILTOCANDIDATE  
-- Parameters : Exec [usp_IU_EmailToCandidate]   

-- Update History :                                   
 -- Updated By: Hrishikesh Nangare                                 
 -- Updated On: 23 September 2024                                    
 -- Description: Added Insert statement for EmailToCandidateTemplateTxn table
-- =============================================  
@EmailTo VARCHAR(MAX)= NULL,  
@EmailSubject VARCHAR(MAX)= NULL,  
@EmailBody VARCHAR(MAX)= NULL,  
@CCTo  VARCHAR(MAX)= NULL,  
@BCCTo VARCHAR(MAX)= NULL,
@TenantTemplateTxnID INT = 0
AS  
     BEGIN  
         BEGIN TRY  
            -- SET NOCOUNT ON added to prevent extra result sets from  
  
            SET NOCOUNT ON;  
            DECLARE @ID INT= 0;  
            DECLARE @EmailToCandidateTxnID INT= 0, @EmailToClientTxnID INT= 0;  
            DECLARE @EmailSentTypeID INT= NULL;  
            DECLARE @UserID INT= 1;
            DECLARE @UserTypeID INT= 2;
			DECLARE @FromEmailID INT=1
            DECLARE @RequirementID INT=NULL
			DECLARE @CompanyID INT=1

			INSERT INTO [dbo].[EmailToCandidate]  
             ([FromEmailID],  
              [EmailTo],  
              [EmailSubject],  
              [EmailBody],  
              [EmailSentDate],  
              [EmailSentTypeID],  
              [RequirementID],  
              [UserID],  
              [CompanyID],  
              [UserTypeID],  
              [IsSecureEmail]  
             )  
             VALUES  
             (@FromEmailID,  
              RTRIM(LTRIM(@EmailTo)),  
              RTRIM(LTRIM(@EmailSubject)),  
              RTRIM(LTRIM(@EmailBody)),  
              GETDATE(),  
              @EmailSentTypeID,  
              @RequirementID,  
              @UserID,  
              @CompanyID,  
              @UserTypeID,  
              0  
             );  
            SET @ID = IDENT_CURRENT('EmailToCandidate'); 
			 
			INSERT INTO [dbo].[EmailToCandidateTenantTemplateTxn]
			(
				[EmailToCandidateID],
				[TenantTemplateTxnID]
			)
			VALUES
			(
				@ID, 
				@TenantTemplateTxnID
			)

            IF(@ID <> 0  OR @ID IS NOT NULL)  
                 BEGIN 
                     --insert into replica table for send mail   
  
                     EXEC Usp_SC_IU_EmailToCandidateCCANDBCC  
                          @ID,  
                          @CCTo,  
                          @BCCTo; 
					 
					 EXEC Usp_SC_IU_Replica_EmailToCandidate @ID;                         
                 END;  
			SELECT @ID
                 
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

