
CREATE PROCEDURE [dbo].[Beta_usp_IU_Replica_EmailToCandidate]
-- =============================================
--	Author		: HARESH KYADA
--	Create date	: 27-09-2018
--	Description	: Insert Replica_EmailToCandidate generate FOR EMAIL SERVICE
--	Parameters	: Exec [Beta_usp_IU_Replica_EmailToCandidate] 
-- =============================================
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
					 ,[CompanyID] 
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
					,CompanyID
				FROM EmailToCandidate WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
		
				SET IDENTITY_INSERT Replica_EmailToCandidate OFF
		
				--REPLICA Replica_EmailToCandidateTxn
				SET IDENTITY_INSERT Replica_EmailToCandidateTxn ON
				INSERT INTO Replica_EmailToCandidateTxn(EmailToCandidateTxnID,EmailToCandidateID, CandidateID,CompanyID)
					SELECT EmailToCandidateTxnID,EmailToCandidateID,CandidateID,CompanyID FROM EmailToCandidateTxn WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID


				SET IDENTITY_INSERT Replica_EmailToCandidateTxn OFF
		
				--END OF Replica_EmailToCandidateTxn

				INSERT INTO [dbo].[Replica_EmailToCandidateBCC]([EmailToCandidateID],[BCCTo],CompanyID) 
				  SELECT  EmailToCandidateID,BCCTo,CompanyID FROM EmailToCandidateBCC WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
    
				INSERT INTO [dbo].[Replica_EmailToCandidateCC]( [EmailToCandidateID],[CCTo],CompanyID)  
    			SELECT  EmailToCandidateID,CCTo,CompanyID FROM EmailToCandidateCC WITH(NOLOCK) WHERE EmailToCandidateID=@EmailToCandidateID
    
				INSERT INTO [dbo].[Replica_EmailToCandidateAttachment]
				  (
					 [EmailToCandidateID]
					,[AttachmentName]
					,[AttachedDocument]
					,[DocumentExtension]
					,[DocumentType]
					,[CreatedModifiedDate]
					,CompanyID
				  )  
			  SELECT AA.EmailToCandidateID
					,RTRIM(LTRIM(AA.AttachmentName))
					,AA.AttachedDocument
					,RTRIM(LTRIM(AA.DocumentExtension))
					,RTRIM(LTRIM(AA.DocumentType))
					,AA.[CreatedModifiedDate]
					,AA.CompanyID
				FROM [EmailToCandidateAttachment] AA Where [EmailToCandidateID] = @EmailToCandidateID
			END		

	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

