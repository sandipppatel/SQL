

CREATE PROCEDURE [dbo].[Usp_SC_IU_Replica_EmailToCandidate]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/21/2022
-- Description	: Insert Replica_EmailToCandidate generate FOR EMAIL SERVICE
-- Parameters	: Exec Usp_SC_IU_Replica_EmailToCandidate
-- =============================================
-- Add the parameters for the stored procedure here		
@EmailToCandidateID INT=NULL
AS
BEGIN
	BEGIN TRY
		IF (@EmailToCandidateID IS NOT NULL OR @EmailToCandidateID<>0)
			BEGIN
				SET IDENTITY_INSERT Replica_EmailToCandidate ON

				 INSERT INTO [dbo].[Replica_EmailToCandidate]
				  (  EmailToCandidateID
					 ,[FromEmailID]
					 ,[EmailTo]
					 ,[EmailSubject]
					 ,[EmailBody]
					 ,[EmailSentDate]
					 ,[EmailSentTypeID]
					 ,[RequirementID]
					 ,[UserID] 
					 ,UserTypeID
					)
			
				SELECT 
					EmailToCandidateID
					,FromEmailID
					,EmailTo
					,EmailSubject
					,EmailBody
					,EmailSentDate
					,EmailSentTypeID
					,RequirementID
					,UserID
					,UserTypeID
				FROM EmailToCandidate WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
		
				SET IDENTITY_INSERT Replica_EmailToCandidate OFF
		
				--REPLICA Replica_EmailToCandidateTxn
				SET IDENTITY_INSERT Replica_EmailToCandidateTxn ON
								
				DECLARE @EmailToClientTxnID INT = 0
				
				SET @EmailToClientTxnID = (SELECT TOP 1 EmailToClientTxnID FROM EmailToCandidateTxn WITH(NOLOCK)
				WHERE EmailToCandidateID=@EmailToCandidateID)

				INSERT INTO Replica_EmailToCandidateTxn(EmailToCandidateTxnID,EmailToCandidateID, CandidateID, EmailToClientTxnID)
					SELECT EmailToCandidateTxnID,EmailToCandidateID,ISNULL(CandidateID,0),@EmailToClientTxnID FROM EmailToCandidateTxn WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
				
				SET IDENTITY_INSERT Replica_EmailToCandidateTxn OFF
		
				
				INSERT INTO [dbo].[Replica_EmailToCandidateBCC]([EmailToCandidateID],[BCCTo]) 
				SELECT  EmailToCandidateID,BCCTo FROM EmailToCandidateBCC WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
    
				INSERT INTO [dbo].[Replica_EmailToCandidateCC]( [EmailToCandidateID],[CCTo])  
    			SELECT  EmailToCandidateID,CCTo FROM EmailToCandidateCC WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
    
				INSERT INTO [dbo].[Replica_EmailToCandidateAttachment]
				  (
					 [EmailToCandidateID]
					,[AttachmentName]
					,[AttachedDocument]
					,[DocumentExtension]
					,[DocumentType]
					,[CreatedModifiedDate]
				  )  
				SELECT AA.EmailToCandidateID
					,RTRIM(LTRIM(AA.AttachmentName))
					,AA.AttachedDocument
					,RTRIM(LTRIM(AA.DocumentExtension))
					,RTRIM(LTRIM(AA.DocumentType))
					,AA.[CreatedModifiedDate]
				FROM  [EmailToCandidateAttachment] AA Where [EmailToCandidateID] = @EmailToCandidateID
			END
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

